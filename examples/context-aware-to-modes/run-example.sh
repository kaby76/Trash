#!/usr/bin/env bash
set -euo pipefail
export MSYS2_ARG_CONV_EXCL='*'
cd "$(dirname "$0")"

parse='../../src/trparse/bin/Release/net11.0/trparse.dll'
split='../../src/trsplit/bin/Release/net11.0/trsplit.dll'
query='../../src/trxquery/bin/Release/net11.0/trxquery.dll'
sponge='../../src/trsponge/bin/Release/net11.0/trsponge.dll'
interp='../../src/trinterp/bin/Release/net11.0/trinterp.dll'
tree='../../src/trtree/bin/Release/net11.0/trtree.dll'

scratch=$(mktemp -d decaf-mode-XXXXXXXX)
trap 'case "$scratch" in decaf-mode-*) rm -rf -- "$scratch" ;; esac' EXIT

# ANTLR4 modes require a lexer grammar, so split the combined grammar first.
dotnet "$parse" -t ANTLRv4 Decaf.g4 \
    | dotnet "$split" \
    | dotnet "$sponge" -o "$scratch/split"

# Turn the parser-identified array-size context into an explicit lexer mode.
# Keep the lexer's bundle member name at the root of the next parse result.
cp "$scratch/split/DecafLexer.g4" "$scratch/DecafLexer.g4"
dotnet "$parse" -t ANTLRv4 "$scratch/DecafLexer.g4" \
    | dotnet "$query" -q add-array-mode.xq \
    | dotnet "$sponge" -o "$scratch/rewritten"
cp "$scratch/split/DecafParser.g4" "$scratch/rewritten/DecafParser.g4"

# The ordinary lexer now emits INT_LITERAL inside brackets. No
# --context-aware-lexing switch is needed.
dotnet "$parse" -t ANTLRv4 \
    "$scratch/rewritten/DecafLexer.g4" \
    "$scratch/rewritten/DecafParser.g4" \
    | dotnet "$interp" \
    | dotnet "$parse" --allstar input.decaf \
    | dotnet "$tree" --text
