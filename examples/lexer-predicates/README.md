# Find lexer alternatives starting with semantic predicates

Run `find-lexer-predicates.sh` with no arguments from a directory containing
grammar directories with `desc.xml` files:

```sh
cd ~/issues/g4-current
bash ~/issues/trash-release-5.3.0/examples/lexer-predicates/find-lexer-predicates.sh
```

The script prints one line per `.g4` file with a **top-level lexer rule
alternative whose first element is a semantic predicate**. The line contains
its path relative to the search directory and the names of matching rules.
For example, `javascript/javascript` reports `HashBangLine` and
`TemplateCloseBrace`, the leading predicates implicated in
[grammars-v4 issue #5284](https://github.com/antlr/grammars-v4/issues/5284).
Predicates after a literal, such as JavaScript's
`RegularExpressionLiteral`, are excluded. The predicates later in the
alternatives of `apex/apex.g4` are excluded too.

To run the small included fixtures:

```sh
cd ~/issues/trash-release-5.3.0/examples/lexer-predicates/fixtures
bash ../find-lexer-predicates.sh
```

Expected stdout:

```text
with-predicate/WithPredicateLexer.g4: FIRST,IN_MODE
```

The fixture also has a parser predicate, a lexer action containing `?`, a
predicate after a lexer literal, a predicate at the start of a nested block
alternative, and a leading predicate in a lexer mode. Only the leading
top-level lexer alternatives are reported.

The XQuery selects `lexerRuleSpec` nodes where the **first `lexerElement` of a
top-level `lexerAlt`** has both `actionBlock` and `QUESTION`, matching the
ANTLRv4 grammar's semantic-predicate syntax. This targets the direct
start-state caching problem in #5284; predicates reachable first through
fragment references or nested blocks need further analysis. The script uses
`find` plus `while read` so discovery and checking overlap, following
`scripts/parse-action-free.sh`. It skips generated projects and
`node_modules`, parses each `.g4` in the directory containing a `desc.xml`,
and reports parse or query failures on stderr.
The related `find-action-free-grammars.sh` excludes action blocks, so it
cannot serve as the finder for predicates.
