#!/bin/sh
# Point Casks/melodious.rb at the latest stable Melodious release.
#
# Reads the release and its asset SHA-256 digests from the GitHub API, so
# nothing is downloaded. Pre-releases are skipped: releases/latest never
# returns one. Prints the new version on stdout when it changed the cask,
# and nothing when the cask is already current.
set -eu

cask=${1:-Casks/melodious.rb}
repo=schlambos/harmony-hub-control

release=$(gh api "repos/$repo/releases/latest")
tag=$(printf '%s' "$release" | jq -r .tag_name)
version=${tag#v}
current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$cask")

if ! printf '%s' "$version" | grep -Eq '^[0-9]+(\.[0-9]+)+$'; then
    echo "Unexpected release tag '$tag'" >&2
    exit 1
fi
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
