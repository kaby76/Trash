#!/usr/bin/env bash
set -euo pipefail

# Run from a generated app for one combined grammar, after its normal tests.
stem=${1:?combined grammar name required}
source_grammar="$stem.g4"
[[ -f "$source_grammar" ]] || source_grammar="parser/$stem.g4"
[[ -f "$source_grammar" ]] || { echo "Missing $stem.g4" >&2; exit 1; }
[[ -f clean.sh && -f clean.ps1 ]] || { echo 'Missing clean scripts' >&2; exit 1; }

files=()
search_dirs=(.)
[[ -d parser ]] && search_dirs+=(parser)
shopt -s nullglob
for dir in "${search_dirs[@]}"; do
    for file in "$dir"/"$stem"*; do
        [[ -f "$file" && "$file" != "$dir/$stem.g4" ]] && files+=("$file")
    done
done
shopt -u nullglob
(( ${#files[@]} > 0 )) || { echo "No generated $stem files found" >&2; exit 1; }

snapshot=$(mktemp -d "$PWD/.clean-test.XXXXXX")
case "$snapshot" in "$PWD"/.clean-test.*) ;; *) echo "Unexpected snapshot path: $snapshot" >&2; exit 1 ;; esac
trap 'rm -rf -- "$snapshot"' EXIT

for file in "${files[@]}"; do
    mkdir -p -- "$snapshot/$(dirname "$file")"
    cp -- "$file" "$snapshot/$file"
done

assert_clean() {
    local script=$1 file
    for file in "${files[@]}"; do
        if [[ -e "$file" ]]; then
            echo "$script left generated file $file" >&2
            return 1
        fi
    done
    [[ -f "$source_grammar" ]] || { echo "$script removed source grammar $source_grammar" >&2; return 1; }
}

bash clean.sh
assert_clean clean.sh

for file in "${files[@]}"; do
    mkdir -p -- "$(dirname "$file")"
    cp -- "$snapshot/$file" "$file"
done

pwsh -NoProfile -File clean.ps1
assert_clean clean.ps1
