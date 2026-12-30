# Examples

Runnable examples demonstrating common Trash toolchain workflows.

| Directory | Description |
|-----------|-------------|
| [`arithmetic-congocc/`](arithmetic-congocc/) | Convert the arithmetic ANTLR4 grammar to CongoCC, compile Java, and parse an input |
| [`congocc-split/`](congocc-split/) | Combine separate action-free ANTLR4 grammars and generate a CongoCC parser with syntactic SCAN guards |
| [`congocc-rule-boundary/`](congocc-rule-boundary/) | Keep a nested repetition from consuming the first token of the next rule in a CongoCC parser |
| [`ast-during-parse/`](ast-during-parse/) | Construct pipeable `.pt` ASTs on AllStar's committed rule-exit events, without constructing a CST |
| [`ast-rewrite/`](ast-rewrite/) | Prototype a separate ANTLR3-like `.ast` rewrite mapping from AllStar CSTs to JSON ASTs |
| [`abnf-interp/`](abnf-interp/) | Parse ABNF/BNF files using generated `.interp` files (no code generation step) |
| [`abnf-frontend/`](abnf-frontend/) | Compile a grammar written in ABNF to `.interp` files and parse its input with AllStar |
| [`antlr4-sort/`](antlr4-sort/) | Sort all ANTLR4 parser rules alphabetically with XQuery4, including EOF-terminated start rules |
| [`antlr-ng-class-syntax/`](antlr-ng-class-syntax/) | Render ANTLR4 grammar rules in the proposed antlr-ng `grammar { lexer { ... } parser { ... } }` layout using XQuery4 |
| [`antlr-sll-predicate-cache/`](antlr-sll-predicate-cache/) | Reproduce ANTLR 4.13.1's SLL predicate-context merge blowup and compare bounded C# runs with AllStar SLL/LL |
| [`bison-frontend/`](bison-frontend/) | Compile Bison productions with a separate ANTLR4 lexer and parse input with AllStar |
| [`case-insensitive-lexer/`](case-insensitive-lexer/) | Expand ASCII case-insensitive ANTLR4 lexer literals, ranges, and character sets with XQuery4 |
| [`context-aware-lexing/`](context-aware-lexing/) | Parse a Decaf array declaration whose overlapping integer tokens require parser-directed lexical selection |
| [`context-aware-to-modes/`](context-aware-to-modes/) | Rewrite Decaf's overlapping integer tokens to an explicit ANTLR4 lexer mode with XQuery4, then parse without context-aware lexing |
| [`combine-custom-channels/`](combine-custom-channels/) | Combine split ANTLR4 grammars and use XQuery4 to map custom lexer channels to HIDDEN |
| [`first/`](first/) | Compute nullable parser rules and grammar-theoretic FIRST sets with an XQuery4 fixed-point analysis |
| [`g4x-exclusion/`](g4x-exclusion/) | Compile and run G4X lexer set difference for named rules and literals |
| [`g4x-interp/`](g4x-interp/) | Generate tables from case-neutral G4X lexer/parser grammars and verify a left-recursive expression tree with AllStar |
| [`rex-interp/`](rex-interp/) | Generate tables from basic REx arithmetic and list grammars, verify parse trees, and check rejection of invalid input |
| [`rex-sort/`](rex-sort/) | Sort REx syntax and lexical rules alphabetically using XQuery4 while preserving their parse-tree content |
| [`ixml-interp/`](ixml-interp/) | Compile basic scannerless iXML directly to interpreter tables, with arithmetic and separated-list tree checks |
| [`ixml-to-antlr4/`](ixml-to-antlr4/) | Convert an iXML grammar to Antlr4 syntax using a five-pass XQuery Update pipeline (structural syntax, encoded characters, character sets, inline-set extraction, separator quantifiers) |
| [`java27-g4x/`](java27-g4x/) | Compile a Java 27 G4X lexer/parser to `.interp` tables and parse Java inputs with grammar-selected context-aware ALL(*) |
| [`java-antlr/`](java-antlr/) | Generate a Java-target Antlr4 parser for the Java grammar, build, and run |
| [`java-allstar-xquery/`](java-allstar-xquery/) | Interpret the Java grammar with AllStar and XQuery4 parser predicates, then parse Java sources from an OpenJDK 21 PAX/tar bundle |
| [`kleene/`](kleene/) | Eliminate direct left and right recursion from parser rules using XQuery Update scripts (`kleene-lr.xq`, `kleene-rr.xq`), replacing recursive alternatives with Kleene-star EBNF |
| [`lark-to-antlr4/`](lark-to-antlr4/) | Convert a Lark grammar to Antlr4 syntax using a multi-pass XQuery Update pipeline |
| [`linvast-ast/`](linvast-ast/) | Build the same pipeable identifier and integer AST nodes during AllStar parsing with C, Java, Kotlin, and Lua LINVAST grammars |
| [`rule-names/`](rule-names/) | Construct XML containing one element for every parser-rule name selected from an ANTLR4 grammar parse tree |
| [`split-literals/`](split-literals/) | Declare lexer tokens for parser string literals inline before splitting a combined ANTLR4 grammar |
| [`ungroup/`](ungroup/) | Expand a plain grouped alternative `(X \| Y) B` into distributed top-level alternatives `X B \| Y B` using an XQuery Update script with an external variable parameter |
| [`strip-leading-attrs/`](strip-leading-attrs/) | Remove hidden-channel token attributes before `lexer`/`parser` in `grammarDecl` using an XQuery element constructor |
| [`tree-sitter-to-w3c-ebnf/`](tree-sitter-to-w3c-ebnf/) | Convert Tree-sitter `grammar.json` rules to structural W3C EBNF with XQuery4, explicitly marking unsupported constructs |
| [`w3cebnf-frontend/`](w3cebnf-frontend/) | Compile a basic W3C EBNF grammar to `.interp` tables and parse its input with AllStar |
| [`vmf-congocc/`](vmf-congocc/) | Convert a VMF lexer with negated and escaped character sets to CongoCC, then parse a quoted value |
| [`words-congocc/`](words-congocc/) | Convert an ANTLR4 Words grammar to CongoCC with XQuery4, then build and run the Java parser |
| [`xpath31-to-antlr4/`](xpath31-to-antlr4/) | Parse the XPath 3.1 EBNF grammar using generated `.interp` files built from the XPath 3.1 meta-grammar (work in progress) |
| [`xquery-contextual-lexing/`](xquery-contextual-lexing/) | Use XQuery4 lexer predicates and parser-rule hooks to distinguish declared hyphenated identifiers from subtraction |

Each example directory contains a `run-example.sh` and its own `README.md`.

## Testing

Run every example as an integration test with:

```sh
bash test.sh
```

The repository-wide `tests/all-tests.sh` driver also invokes this test. Every
example must complete successfully. Examples with deterministic output can add
a `test-example.sh` containing stronger assertions; `first/`, for example,
compares its output with `expected.txt`.
