#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

scratch="$(mktemp -d ./left-factor-test-XXXXXXXX)"
scratch="$(cd "$scratch" && pwd)"
input="$PWD/in2.txt"
trap 'case "$scratch" in "$PWD"/left-factor-test-*) rm -rf -- "$scratch" ;; esac' EXIT
mkdir -p "$scratch/nest" "$scratch/cases"

dotnet trash parse -t ANTLRv4 Nest.g4 \
  | dotnet trash xquery -q factor-common-ends.xq stmt \
  | dotnet trash text --text > "$scratch/nest/Nest.g4"

grep -Eq ":expr \( '=' expr \)\? EOF" "$scratch/nest/Nest.g4"
dotnet trash parse -t ANTLRv4 "$scratch/nest/Nest.g4" >/dev/null

check_factored() {
  local name="$1" rule="$2" input_file="$3" expected="$4"
  dotnet trash parse -t ANTLRv4 "grammars/$name.g4" \
    | dotnet trash xquery -q factor-common-ends.xq "$rule" \
    | dotnet trash text --text > "$scratch/cases/$name.g4"
  grep -Fq "$expected" "$scratch/cases/$name.g4"
  dotnet trash parse -t ANTLRv4 "$scratch/cases/$name.g4" \
    | dotnet trash interp \
    | dotnet trash parse --allstar --no-output "inputs/$input_file"
  echo "$name: factored grammar parsed $input_file"
}

check_recursive() {
  local name="$1"
  dotnet trash parse -t ANTLRv4 "grammars/$name.g4" \
    | dotnet trash text --text > "$scratch/cases/$name-original.g4"
  dotnet trash parse -t ANTLRv4 "grammars/$name.g4" \
    | dotnet trash xquery -q factor-common-ends.xq block \
    | dotnet trash text --text > "$scratch/cases/$name.g4"
  cmp "$scratch/cases/$name-original.g4" "$scratch/cases/$name.g4"
  dotnet trash parse -t ANTLRv4 "$scratch/cases/$name.g4" \
    | dotnet trash interp \
    | dotnet trash parse --allstar --no-output inputs/block.txt
  echo "$name: recursive block left unchanged"
}

check_factored CookieBefore avPair cookie.txt "avPair :TOKEN ( '=' TOKEN )? ';'"
check_factored AbnfBefore rule_ abnf.txt "rule_ :ID ( '=' ID | '=/' ID ) NEWLINE"
check_factored ChoiceBefore command choice.txt "command :'write' ( STRING | ID ) ';'"
check_recursive RecursiveBlock
check_recursive IndirectCycle

(
  cd "$scratch/nest"
  dotnet trash gen -t CSharp -o "$scratch/nest/generated/" Nest.g4 >/dev/null
)
grep -Eq ":expr \( '=' expr \)\? EOF" "$scratch/nest/generated/Generated-CSharp/Nest.g4"
(
  cd "$scratch/nest/generated/Generated-CSharp"
  bash build.sh >/dev/null
  bash run.sh --sll --no-output "$input"
)

echo 'Factored Nest grammar built and parsed in2.txt with pure SLL.'
