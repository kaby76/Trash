#!/usr/bin/env bash
# Run from the directory to search. Print lexer rules whose alternatives
# start with semantic predicates (the start-state cache pattern in issue #5284).
# The find/read loop streams results, as in scripts/parse-action-free.sh.
set -euo pipefail

if (( $# != 0 )); then
    echo "usage: bash find-lexer-predicates.sh (run from the directory to search)" >&2
    exit 2
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
root=$(pwd -P)
matches=0
failures=0
log=$(mktemp)
trap 'rm -f -- "$log"' EXIT

# Process each desc.xml as soon as find discovers it. Do not use $(find ...),
# which collects every path before the first grammar can be checked.
while IFS= read -r -d '' desc; do
    grammar_dir=${desc%/desc.xml}
    while IFS= read -r -d '' grammar; do
        if result=$(
            cd -- "$grammar_dir"
            dotnet trash parse -t ANTLRv4 "${grammar##*/}" 2>"$log" |
                dotnet trash xquery -q "$script_dir/lexer-predicates.xq" 2>>"$log"
        ); then
            if [[ -n "$result" ]]; then
                printf '%s: %s\n' "${grammar#"$root"/}" "$result"
                ((matches += 1))
            fi
        else
            printf 'Could not inspect %s:\n' "${grammar#"$root"/}" >&2
            cat -- "$log" >&2
            ((failures += 1))
        fi
    done < <(find "$grammar_dir" -maxdepth 1 -type f -name '*.g4' -print0)
done < <(find "$root" -type d \( -name .git -o -name 'Generated-*' \
    -o -name node_modules -o -name obj -o -name bin \) -prune -o \
    -type f -name desc.xml -print0)

printf 'Found lexer predicates in %d grammar file(s); %d inspection failure(s).\n' \
    "$matches" "$failures" >&2
(( failures == 0 ))
