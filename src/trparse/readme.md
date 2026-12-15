# trparse

## Summary

Parse a grammar or use generated parse to parse input

## Description

Parse files and output to stdout parse tree data.
For source files other than the standard grammar formats, the default outside
a `Generated-CSharp...` working directory is ALL(*) interpreted parsing.
It reads the `.interp` PAX/tar bundle from stdin, as produced by `trinterp`.
A sibling `Generated-CSharp...` directory is not selected implicitly. To use
a generated parser, run inside its directory or pass `-p`/`--parser` (or
`-t gen`) explicitly.

If using positional args on the command line, a file is parsed
depending on the extension of the file name.  The recognized extensions are
listed in the [Supported grammars](#supported-grammars) table below.

You can force the type of parse with the `--type` command-line option.
Accepted values:

* `G4X` — Trash's ANTLR4 grammar fork (`.g4x`, `.g4x`)
* `AstMapping` — AST rewrite mappings (`.ast`)
* `ANTLRv4` — ANTLRv4 (`.g4`)
* `ANTLRv3` — ANTLRv3 (`.g3`)
* `ANTLRv2` — ANTLRv2 (`.g2`)
* `Bison` — Bison/Yacc (`.y`)
* `Lark` — Lark (`.lark`)
* `rex` — Rex (`.rex`)
* `LBNF` — LBNF/BNF Converter (`.cf`)
* `W3CEBNF` — W3C EBNF (`.ebnf`)
* `Iso14977` — ISO 14977 EBNF (`.iso14977`, `.iso`)
* `ABNF` — IETF ABNF (`.abnf`)
* `Javacc` — JavaCC (`.jj`, `.jjt`)
* `CongoCC` — CongoCC (`.ccc`)
* `Pegjs` — PEG.js (`.pegjs`)
* `Pest` — Pest (`.pest`)
* `Xtext` — Xtext (`.xtext`)
* `Grammophone` — Grammophone
* `Princeton` — Princeton BNF
* `pegen_v3_10` — Python pegen (`.peg`)

## Supported grammars

| Grammar | File suffix | `--type` value |
|---------|-------------|----------------|
| G4X | `.g4x`, `.g4x` | `G4X` |
| AST rewrite mapping | `.ast` | `AstMapping` |
| ANTLRv4 | `.g4` | `ANTLRv4` |
| ANTLRv3 | `.g3` | `ANTLRv3` |
| ANTLRv2 | `.g2` | `ANTLRv2` |
| Bison/Yacc | `.y` | `Bison` |
| Lark | `.lark` | `Lark` |
| Rex | `.rex` | `rex` |
| LBNF (BNF Converter) | `.cf` | `LBNF` |
| W3C EBNF | `.ebnf` | `W3CEBNF` |
| ISO 14977 EBNF | `.iso14977`, `.iso` | `Iso14977` |
| IETF ABNF | `.abnf` | `ABNF` |
| JavaCC | `.jj`, `.jjt` | `Javacc` |
| CongoCC | `.ccc` | `CongoCC` |
| PEG.js | `.pegjs` | `Pegjs` |
| Pest | `.pest` | `Pest` |
| Xtext | `.xtext` | `Xtext` |
| Grammophone | — | `Grammophone` |
| Princeton BNF | — | `Princeton` |
| Python pegen | `.peg` | `pegen_v3_10` |

## Earley ATN-based parsing (interp files)

As an alternative to a pre-built generated parser, `trparse` can parse input
directly from the `.interp` files produced by `trinterp`, using a from-scratch
Earley parser over the serialized ATN.  No generated C# code and no
`Antlr4.Runtime.Standard` deserialization are involved.

Select Earley explicitly with `--earley`, and provide both the parser and
lexer interp files:

    dotnet trash parse --earley --pinterp abbParser.interp --linterp abbLexer.interp input.abb

The output is the same `ParsingResultSet` JSON format as all other `trparse`
modes, so every downstream Trash Toolkit tool (`trtree`, `trxgrep`, etc.)
works without modification.

### Piped ALL(*) interpretation

Outside `Generated-CSharp...`, ALL(*) is the default for ordinary source files.
Without `-L`, it reads a PAX/tar bundle containing root-level
`.interp` files from stdin. The bundle is the default output of `trinterp`:

    dotnet trash parse Arithmetic.rex | dotnet trash interp |
        dotnet trash parse -i '1+2*3' | dotnet trash tree --text -a

Provide the input text with `-i`, positional files, or `--xf`; `-x` cannot
share stdin with the table bundle. The interpreter files are staged in a
temporary directory for the parse and removed afterward. If the bundle has
more than one parser/lexer pair, select one with `--pinterp` and `--linterp`.
If both named files already exist on disk, they are used directly instead.
Supplying `-L` retains the existing directory-based behavior and does not
consume a table bundle from stdin.

### Parsing source members of a PAX/tar bundle

`--bundle-glob PATTERN` reads a PAX/tar bundle from stdin and parses only
matching regular-file members. The default output is a PAX/tar bundle with
every original member retained, followed by a `.pt` and `.errors` member for
each selected source. Names retain the source extension and directory, e.g.
`src/pkg/Foo.java` produces `src/pkg/Foo.java.pt` and
`src/pkg/Foo.java.errors`. Existing output names are never overwritten: a
collision is an error. A pattern with no matches passes the input files
through unchanged. The output is staged in a temporary file before being
published to stdout, so a large bundle needs scratch disk space roughly
equal to its output size.

Patterns match member paths, not disk paths, and are case-sensitive. `*` and
`?` match within one path component; `**` crosses directories, including zero
directories in `**/`. Thus `src/**/*.java` matches both `src/Foo.java` and
`src/pkg/Foo.java`. `--bundle-glob` cannot be combined with `-i`, `-x`,
`--xf`, or positional input files. With `--allstar`, specify `-L` because
stdin now contains sources rather than an interpreter-table bundle.
If the archive includes a top-level directory such as `jdk-jdk-27-ga/`,
match that directory too: `jdk-jdk-27-ga/src/**/*.java`, or use
`**/src/**/*.java`. Use `--no-output` when only parse results and timings
are needed; it suppresses the output bundle. PAX global metadata in the
input archive is retained when a bundle is produced.

For example, after downloading the [OpenJDK 21 GA source ZIP](https://github.com/openjdk/jdk/archive/refs/tags/jdk-21-ga.zip),
convert it to PAX/tar and parse just Java sources with the interpreter tables
for `grammars-v4/java/java`:

```bash
unzip -q jdk-21-ga.zip
tar --format=pax -C jdk-jdk-21-ga -cf - src |
    dotnet trash parse --allstar -L /path/to/java/java/interp \
      --bundle-glob 'src/**/*.java' > jdk-21-parsed.tar
```

The ZIP itself is not a PAX/tar bundle; the conversion supplies one. Non-Java
members of `src` remain in `jdk-21-parsed.tar` without parse sidecars.

### Context-aware lexing

The ALL(*) interpreter can lex lazily using the parser's valid-lookahead set.
Specifying `--context-aware-lexing` selects the ALL(*) interpreter, so the
explicit `--allstar` below is optional:

    dotnet trash parse --allstar --context-aware-lexing \
        --pinterp MyParser.interp --linterp MyLexer.interp input.txt

A G4X parser grammar can instead declare
`options { contextAwareLexing=true; }`. `trinterp` writes the setting to its
parser `.interp`, and `trparse` selects this mode automatically when loading
that table. Re-run `trinterp` after changing the grammar option.

At each parser position, lexer rules producing an expected token type are
considered before applying longest-match and rule-order priority. Skip and
off-channel rules remain eligible. If none of the context-valid rules matches,
the lexer falls back to ordinary ANTLR maximal-munch and rule-priority
semantics. Existing lexer modes and `skip`, `type`, `channel`, `mode`,
`pushMode`, and `popMode` commands are honored.

### AST construction during ALL(*) parsing (experimental)

Parse a grammar and its `.ast` rewrite mapping together, then compile the
parse-result set with `trinterp`. The parser `.interp` contains the compiled
mapping table; `--allstar` reduces committed rule exits directly into an AST
without needing a separate mapping file at runtime. The output is still the
ordinary PAX/tar bundle with a
`.pt` parse result, so `trtree`, `trxquery`, and other Trash commands can read
it. No CST or intermediate event list is constructed in this mode. For a
runnable grammar and `.ast` mapping, see
[`examples/ast-during-parse/`](../../examples/ast-during-parse/).

The current implementation accepts ordinary pre-tokenized ALL(*) parsing.
It rejects context-aware lexing, runtime XQuery hooks, and indirect left
recursion. Direct left recursion is reduced at each committed
`PushRecursionContext` event. An `.ast` rule matches the original grammar-rule
child names even after those children have been reduced to AST nodes. In a
pattern, `op:_` captures a child of any grammar name, and
`decl:declarator[ArrDeclNode]` additionally requires the child's reduced AST
kind. A child pattern can end in `?`, `*`, or `+` to match zero-or-one,
zero-or-more, or one-or-more consecutive children of that grammar name;
the matcher backtracks when a later pattern needs a child. For example,
`block('{', items:statement*, '}') -> ^(BlockStatNode ...items)` handles
blocks of any length. In a constructor, `...items` appends each captured
node and splices its children when it has the same AST kind as the new node.
An absent optional capture splices nothing. A plain capture (`item`) must
contain exactly one node. Text captures may join a sequence, for example
`qualifiedName(parts:_+) -> ^(IdNode[parts])`. Separators between repeated
children still need explicit patterns; the repetition operator matches a
single child kind, not an arbitrary grammar fragment.

The mapping is still an experimental structural approximation, not a full
replacement for LINVAST's typed objects, source metadata, and semantic
rewrites. Any partial AST from a failed parse is discarded. See
[`examples/linvast-ast/`](../../examples/linvast-ast/) for expanded C, Java,
Kotlin, and Lua mappings with whole-source fixtures.

### XQuery4 interpreter hooks (experimental)

With `--allstar --xquery-hooks hooks.json`, a manifest can bind lexer and parser
semantic predicates by rule name and predicate index, and bind XQuery4 files to
parser-rule entry/exit. Predicates are read-only; committed parser exits can
update per-input declaration state. The lexer is run lazily so later tokens
can observe those updates. For example:

    {"lexerPredicates":[{"rule":"IDENTIFIER","predicate":0,"query":"hyphen.xq"}],
     "parserRules":[{"rule":"decl","enter":"on-decl-enter.xq","exit":"on-decl-exit.xq"}]}

Query paths are relative to the manifest.
See [`examples/xquery-contextual-lexing/`](../../examples/xquery-contextual-lexing/)
for a runnable grammar, manifest, input, and golden-token test.
See [`examples/java-allstar-xquery/`](../../examples/java-allstar-xquery/) for
parser predicates bound to XQuery4. A parser predicate query receives
`$lookahead1` and `$lookahead2` as token names, `$tree` as the partial parse
tree, and the current rule element as its context item. Set `"predict": true`
when a predicate must participate in alternative prediction; otherwise it is
checked only on the committed path. For example:

    {"parserPredicates":[{"rule":"annotationFieldValue","predicate":0,
      "query":"is-not-identifier-assign.xq","predict":true}]}

The parser-hook state functions currently support the declaration-state use
case; parser actions do not have transactional rollback. Stateful hooks (lexer
or parser predicates and parser-rule entry/exit actions) cannot be combined
with `--indirect-left-recursion`. A source-only hook is supported with indirect
left recursion. Set `"source":{"query":"preprocess.xq"}` in the manifest;
the query receives `$input` and returns ordered, non-overlapping `<edit>`
elements with zero-based UTF-16 `start` and `length` attributes and replacement
text as content. The edits are applied before lexing, and diagnostics map
positions back to the original input. See
[`examples/java27-g4x/`](../../examples/java27-g4x/) for Java Unicode-escape
translation.

Use `--lexer-stats` to write a summary of lexer-rule overlaps observed while
processing the input. Use `--lexer-overlaps` for per-position candidate and
winner details; it implies the summary. Speculative ALL(*) lookahead is not
counted—only committed lexer decisions are recorded. These are runtime corpus
statistics, not a static proof that two lexer-rule languages are disjoint.
The summary distinguishes raw overlaps from effective overlaps in the actual
selection pool after parser-context filtering (or after ordinary fallback),
and reports how many raw overlaps context eliminated.

Use `--parser-stats` with the ALL(*) interpreter to write opt-in prediction and
committed-parse diagnostics to stderr. The report includes per-decision adaptive
prediction calls, DFA hits and misses, lookahead distribution, closure/reach and
prediction-context work, SLL-to-full-context fallbacks, retained DFA estimates,
and committed ATN/rule/event counts. Statistics are disabled by default to keep
normal parsing overhead negligible.

Learned ALL(*) SLL decision DFAs are shared across input files handled by one
`trparse` command. The cache is bound to the immutable parser ATN and is not
used for grammars containing semantic-predicate transitions. Use
`--no-shared-parser-dfa` for cold-DFA diagnostics. The default cache limits are
100,000 states and approximately 64 MiB; change them with
`--parser-dfa-cache-states` and `--parser-dfa-cache-mb`. The public
`ParserPredictionCache.Clear()` API explicitly discards learned data.

To save learned lexer and parser DFAs for a later process, pass
`--write-dfa-cache` to an ALL(*) run. The PAX/tar output then contains the
`.interp` tables, a `trparse.dfacache` member, and the ordinary parse results.
A later `trparse --allstar` without `-L` automatically loads that cache from
stdin before parsing. `--write-dfa-cache-file FILE` additionally writes a
standalone copy if needed. `--write-dfa-cache` requires bundle output and
cannot be combined with `--no-prs`. Add `--no-output` to omit the parse trees
and errors from the warm-up bundle while retaining the tables and DFA cache.
This avoids passing potentially large parse results to the next parser.

With `--bundle-glob` and `-L`, a source bundle may also contain a `.dfacache`
member, but it must precede all selected source members. If
`--write-dfa-cache` is set, the output bundle contains an updated
`trparse.dfacache` as its first member. Loading and writing times appear in
`--interp-timings` and are included in `TT`. Cache loading is unavailable
with `--earley` or `--timeout`.

The cache has a format version and SHA-256 hashes of both `.interp` files;
loading fails if either table differs. Parser DFAs are omitted when sharing is
disabled by semantic predicates or when the parser cache is saturated. The
lexer DFA is still saved. `--no-shared-parser-dfa` skips a stored parser DFA
while loading the lexer DFA, making it useful for comparative measurements.

To inspect the learned automata, add `--dfa-dot DIRECTORY` to an ALL(*) parse.
After all inputs finish, trparse writes one Graphviz `.dot` file per learned
parser decision and per lexer mode into that directory. Parser edges are labeled
with token names; lexer edges show input characters. Dashed parser edges mark
cases where a completed alternative remains live alongside another path.
These graphs contain only states reached by the supplied inputs and retained in
the command-scoped DFA caches. They are not a complete static DFA for every
possible input, and full-context LL fallback is not represented as a DFA.
The option works with `--no-output`; it requires ALL(*) without `--timeout` or
`--no-shared-parser-dfa`. For example:

```sh
trparse --allstar -L interp --no-output --dfa-dot dfa-dot examples/input.txt
dot -Tsvg dfa-dot/parser-decision-1-precedence-0.dot -o decision-1.svg
```

For example, from a grammar directory containing `interp/` and `examples/`:

```sh
trparse --allstar -L interp --write-dfa-cache --no-output \
  examples/warm.sql > warmed.tar
cat warmed.tar | trparse --allstar --no-output --interp-timings \
  examples/other.sql
```

An experimental conservative LL(1) decision-table bypass is retained in the
code and differential performance tests, but is disabled in production because
the DOT corpus did not show a reliable improvement. All production decisions
currently retain adaptive ALL(*) prediction; `--parser-stats` consequently
reports zero LL(1) bypasses.

### Indirect left recursion

Use `--indirect-left-recursion` for interp grammars in which a rule can invoke
itself through one or more other rules. The option selects the ALL(*) interp
path and enables fixed-point, seed-growing rule evaluation. Parse events retain
every grammar-rule invocation, so tree construction produces the original
indirectly recursive rule nesting and grows it left-associatively:

    dotnet trash parse --indirect-left-recursion -L interp input.txt

This opt-in path is intended for grammars that ANTLR normally rejects during
code generation. It can be combined with `--context-aware-lexing`: the
fixed-point parser requests tokens on each grammar path and retains only the
tokens of the selected parse. It cannot currently be combined with
stateful `--xquery-hooks`; source-only hooks are supported.

### Per-file timeout

`--timeout N` gives each input file at most N wall-clock seconds. A timed-out
parse is terminated, its `.errors` member reports the timeout, and later files
are still parsed. The command exits nonzero if any input times out or fails:

    dotnet trash parse -L interp --indirect-left-recursion \
      --timeout 5 examples/*.java > results.tar

The limit is opt-in and works with positional files, `-x`, `--xf`, and
`--bundle-glob`, as well as `-i` or stdin input. It applies to generated and
interpreted parsers. To guarantee termination even if a parser cannot be
interrupted cooperatively, each file runs in a child process when this option
is set. Startup and table loading count toward the wall-clock limit; learned
lexer/parser DFA caches are not shared between files in this mode. Bundle
output (the default) is required. `--no-output` is supported. Because each
worker has separate timing state, `--perf` cannot report aggregate PT/PR in
this mode; the overall TT and `--per-file` lines remain available.

## Usage

    dotnet trash parse (<string> | <options>)*
    -i, --input        Parse the given string as input.
    -t, --type         Specifies type of grammar: ANTLRv4, ANTLRv3, ANTLRv2, Bison, rex, pegen_v3_10
    -p, --parser       Location of pre-built parser (aka the trgen Generated/ directory)
        --pinterp      Path to parser .interp file (Earley ATN-based parsing).
        --linterp      Path to lexer .interp file  (Earley ATN-based parsing).
        --allstar      Use the ALL(*) interpreter explicitly.
        --earley       Use the Earley interpreter instead of the default ALL(*).
        --sll          Use SLL prediction only, with no full-context LL fallback.
        --indirect-left-recursion
                       Allow mutually/indirectly left-recursive interp rules.
        --context-aware-lexing
                       Prefer lexer tokens valid in the current ALL(*) parser context.
        --xquery-hooks Manifest for experimental XQuery4 lexer predicates and parser hooks.
        --lexer-stats  Write observed interp lexer-overlap statistics to stderr.
        --lexer-overlaps
                       Write detailed observed overlaps (implies --lexer-stats).
        --parser-stats Write ALL(*) prediction and parser-work statistics to stderr.
        --perf         Write the complete aggregate performance summary to stderr.
        --per-file     Write one performance line per input file to stderr.
        --timeout <seconds>
                       Terminate a file's parse after this many wall-clock seconds
                       and continue with the next file (bundle output only).
        --no-shared-parser-dfa
                       Disable learned parser-DFA reuse across input files.
        --parser-dfa-cache-states <n>
                       Maximum retained shared parser-DFA states (default 100000).
        --parser-dfa-cache-mb <n>
                       Approximate shared parser-DFA budget in MiB (default 64).
        --interp-timings
                       Write separate interp loading, ATN, lexing, parsing, and
                       tree-building timings to stderr.
        --write-dfa-cache
                       Add learned DFAs and .interp tables to output PAX/tar.
        --write-dfa-cache-file FILE
                       Also write a standalone DFA cache file.
        --dfa-dot DIRECTORY
                       Write learned parser and lexer DFA graphs as .dot files.
        --no-output    Parse inputs and build their parse trees, but do not write
                       parsing-result data to stdout. Performance and error
                       diagnostics are still written to stderr.

## Examples

    dotnet trash parse Java.g2
    dotnet trash parse -i "1+2+3"
    dotnet trash parse Foobar.g -t ANTLRv2
    dotnet trash parse --allstar -L interp --no-output input.txt
    dotnet trash parse --perf --per-file --allstar -L interp --no-output input.txt
    dotnet trash parse --allstar --parser-stats -L interp --no-output input.txt
    dotnet trash parse --allstar --sll --parser-stats -L interp --no-output input.txt

`--sll` disables full-context LL fallback. Compare it with the default on the
same inputs and check for parse errors or changed trees as well as elapsed time;
pure SLL can choose a different alternative for context-sensitive grammars.
    echo "1+2+3" | dotnet trash parse | dotnet trash tree --text
    mkdir out; dotnet trash parse MyParser.g4 MyLexer.g4 | dotnet trash sponge -o out

    # Earley interp-based parse (no generated code needed)
    dotnet trash parse abb.g4 | dotnet trash interp -o out/
    dotnet trash parse --earley --pinterp out/abbParser.interp --linterp out/abbLexer.interp input.abb | dotnet trash tree --text

## Current version

Use `--version` to display the installed version.

## License

The MIT License

Copyright (c) 2026 Ken Domino

Permission is hereby granted, free of charge, 
to any person obtaining a copy of this software and 
associated documentation files (the "Software"), to 
deal in the Software without restriction, including 
without limitation the rights to use, copy, modify, 
merge, publish, distribute, sublicense, and/or sell 
copies of the Software, and to permit persons to whom 
the Software is furnished to do so, 
subject to the following conditions:

The above copyright notice and this permission notice 
shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, 
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES 
OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. 
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR 
ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, 
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE 
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
# Artifact bundles

The default output is an ordinary POSIX PAX/tar stream. Each parsed input
produces one `.pt` member containing a single
`ParsingResultSet` JSON object and one UTF-8 `.errors` member. Successful inputs
have an empty `.errors` member. Relative hierarchy below the inputs' common
directory is preserved. Use `--base-directory DIR` to select the stripped root
explicitly; inputs outside it are rejected.
