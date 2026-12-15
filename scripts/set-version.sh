#!/usr/bin/env bash
# Set the shared package version and the local dotnet tool manifest.
set -euo pipefail

if [[ $# -ne 1 || ! $1 =~ ^[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.-]+)?$ ]]; then
    echo "Usage: bash scripts/set-version.sh MAJOR.MINOR.PATCH[-PRERELEASE]" >&2
    exit 2
fi

version=$1
script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd -- "$script_dir/.." && pwd -P)
props="$repo_root/Directory.Build.props"
manifest="$repo_root/.config/dotnet-tools.json"

grep -Eq '<Version>[^<]+</Version>' "$props"
grep -Eq '"version"[[:space:]]*:[[:space:]]*"[^"]+"' "$manifest"

sed -i -E "s#<Version>[^<]+</Version>#<Version>$version</Version>#" "$props"
sed -i -E "s#(\"version\"[[:space:]]*:[[:space:]]*\")[^\"]+(\")#\1$version\2#" "$manifest"

echo "Trash version set to $version in Directory.Build.props and .config/dotnet-tools.json"
