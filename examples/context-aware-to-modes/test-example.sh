#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

diff --strip-trailing-cr -u \
    <(printf '%s\n' "$(cat expected.tree)") \
    <(printf '%s\n' "$(bash run-example.sh)")
echo 'Mode-rewritten Decaf grammar parsed without context-aware lexing.'
