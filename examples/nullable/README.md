# Nullable parser rules with XQuery4

This example computes whether each parser rule in an ANTLR4 grammar can
derive the empty token sequence (epsilon). It reads the parse tree produced by
`dotnet trash parse` and computes a least fixed point over the rules. It
does not require a start symbol and includes unreachable rules.

`nullable.xq` treats an empty alternative, action, or semantic predicate as
nullable. An optional or zero-or-more element is nullable. A one-or-more
element is nullable only when its operand is nullable. A sequence is nullable
when all its elements are nullable; an alternative set is nullable when any
alternative is nullable. Lexer tokens, string literals, wildcard matches, and
EOF consume input and are not nullable.

`Nullable.g4` exercises empty alternatives, action-free recursion, chained
references, grouped suffixes, repetition, a predicate, and an unreachable
rule. The output includes both nullable and nonnullable rules.

Run:

```sh
bash run-example.sh
bash test-example.sh
```

Or use the query with another ANTLR4 grammar:

```sh
dotnet trash parse MyGrammar.g4 | dotnet trash xquery --query nullable.xq
```

The output is sorted by rule name, with `true` meaning nullable. The
expected output for `Nullable.g4` is in `expected.txt`. This example uses
XQuery4 independently of the existing `trnullable` command.
