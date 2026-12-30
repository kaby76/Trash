#!/usr/bin/env bash
# Compute nullability for every parser rule in Nullable.g4.
set -euo pipefail
cd "$(dirname "$0")"

dotnet trash parse Nullable.g4 \
  | dotnet trash xquery --query nullable.xq
