#!/bin/sh
# Point Casks/melodious.rb at the latest stable Melodious release.
#
# Reads the release and its asset SHA-256 digests from the GitHub API, so
# nothing is downloaded. Takes the newest release that is neither a draft nor
# a pre-release and whose tag is a plain version (vX.Y.Z). The tag check
# matters: releases/latest can be a candidate the maintainer published
# without the pre-release flag (v2.6.0-rc4, 2026-12-15). Prints the new
# version on stdout when it changed the cask, and nothing when the cask is
# already current.
set -eu

cask=${1:-Casks/melodious.rb}
repo=schlambos/harmony-hub-control

release=$(gh api "repos/$repo/releases?per_page=30" | jq '
    [.[] | select(.draft == false and .prerelease == false
                  and (.tag_name | test("^v?[0-9]+(\\.[0-9]+)+$")))]
    | first // empty')
if [ -z "$release" ]; then
    echo "No stable release among the newest 30 of $repo" >&2
    exit 1
fi
tag=$(printf '%s' "$release" | jq -r .tag_name)
version=${tag#v}
current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")
if [ "$version" = "$current" ]; then
    exit 0
fi

digest() {
    printf '%s' "$release" |
        jq -r --arg name "Melodious-$version-$1.dmg" \
            '.assets[] | select(.name == $name) | .digest // empty' |
        sed 's/^sha256://'
}
arm=$(digest arm64)
intel=$(digest x64)
for sum in "$arm" "$intel"; do
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "Release $tag lacks a DMG digest for one architecture" >&2
        exit 1
    fi
done

perl -pi -e "
    s/^  version \"[^\"]*\"/  version \"$version\"/;
    s/(sha256 arm:\s+)\"[0-9a-f]{64}\"/\${1}\"$arm\"/;
    s/(intel: )\"[0-9a-f]{64}\"/\${1}\"$intel\"/;
" "$cask"

grep -q "version \"$version\"" "$cask"
grep -q "\"$arm\"" "$cask"
grep -q "\"$intel\"" "$cask"
echo "$version"
