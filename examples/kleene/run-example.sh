#!/usr/bin/env bash
# Apply both Kleene transforms and write Kleene-out.g4.
set -euo pipefail
cd "$(dirname "$0")"

dotnet trash parse Kleene.g4 \
  | dotnet trash xquery -q kleene-lr.xq \
  | dotnet trash xquery -q kleene-rr.xq \
  | dotnet trash text --text > Kleene-out.g4
