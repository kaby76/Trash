#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd -- "$script_dir/.." && pwd -P)
version=$(dotnet msbuild "$repo_root/src/trash/trash.csproj" -getProperty:Version)
: "${trashkey:?Set trashkey to your NuGet API key before publishing}"

dotnet nuget push "$repo_root/src/trash/bin/Release/trash.$version.nupkg" \
    --api-key "$trashkey" --source https://api.nuget.org/v3/index.json
