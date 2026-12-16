# Convert Decaf's overlapping tokens to an ANTLR4 lexer mode

This example rewrites the [context-aware Decaf example](../context-aware-lexing/)
so ordinary ANTLR4 lexing accepts `int i[10];`. In the original combined
grammar, `DECIMAL_LITERAL` and `INT_LITERAL` both match `10`; the earlier
`DECIMAL_LITERAL` wins, but `field_decl` expects `INT_LITERAL`.

`run-example.sh` parses and splits `Decaf.g4`, then applies
[`add-array-mode.xq`](add-array-mode.xq) to the split lexer with `trxquery`.
The query changes `LSQUARE` to push an `ARRAY_SIZE` lexer mode and adds mode
rules that emit `INT_LITERAL` for the digits, emit `RSQUARE` for `]`, and pop
the mode. It also skips whitespace within the mode. The resulting lexer and
unchanged split parser are compiled to `.interp` tables and parse the input
without `--context-aware-lexing`.

```sh
bash run-example.sh
bash test-example.sh
```

The test compares the resulting tree with `expected.tree`. The rewritten
lexer is also valid for native ANTLR4 generation. This is a **Decaf-specific**
rewrite: a lexer mode can replace parser-directed token selection here because
`[` and `]` unambiguously delimit the array-size context. A general conversion
from parser context to lexer modes would need to prove that lexer-visible
delimiters identify every relevant parser context.
