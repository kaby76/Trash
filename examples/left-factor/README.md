# Left factoring an ANTLR4 parser rule

The original [`Nest.g4`](Nest.g4) has two `stmt` alternatives with the same
first and last elements:

```antlr
stmt : expr '=' expr EOF | expr EOF ;
```

[`factor-common-ends.xq`](factor-common-ends.xq) rewrites this as:

```antlr
stmt : expr ( '=' expr )? EOF ;
```

This is the `stmt` refactoring from the nested-expression SLL experiment. The
`expr` rule retains its semantic predicate and competing call alternatives.
Factoring `stmt` avoids asking SLL prediction to distinguish two alternatives
by looking through an entire nested `expr`. It does not repair the general
predicate-related cost in ANTLR's SLL conflict check.

The query operates on the ANTLR4 parse tree. It accepts a rule name and handles
exactly two alternatives whose first and last **atoms** are identical. It
factors one element at each end and makes the differing middle optional when
one alternative has no middle. When both middles are nonempty, it groups them
as alternatives. It follows parser-rule references and skips directly or
indirectly recursive rules, including ANTLR4's special left-recursive operator
rules such as `expression` in `grammars-v4/java/java/JavaParser.g4`. It also
leaves alternatives with actions, predicates, labels, or grouped elements
unchanged. Review the output before applying it to a larger grammar; this
example does not prove equivalence for arbitrary grammar constructs.

The additional small grammars exercise distinct cases:

| Grammar | Rule | Expected result |
| --- | --- | --- |
| [`CookieBefore.g4`](grammars/CookieBefore.g4) | `avPair` | Optional `= value`, like the already factored `av_pair` in grammars-v4's `cookie` grammar. |
| [`AbnfBefore.g4`](grammars/AbnfBefore.g4) | `rule_` | Two nonempty middles for `=` and `=/`, based on ABNF's rule forms. |
| [`ChoiceBefore.g4`](grammars/ChoiceBefore.g4) | `command` | Two nonempty middles selecting `STRING` or `ID`. |
| [`RecursiveBlock.g4`](grammars/RecursiveBlock.g4) | `block` | Direct recursion; no rewrite. |
| [`IndirectCycle.g4`](grammars/IndirectCycle.g4) | `block` | Indirect recursion through `item`; no rewrite. |

These are self-contained teaching grammars, not copies of grammars-v4. The
recursive cases demonstrate the guard; the query does not try to alter
ANTLR4's precedence and associativity handling for recursive rules.

Generate the rewritten grammar as a text stream:

```sh
dotnet trash parse -t ANTLRv4 Nest.g4 \
  | dotnet trash xquery -q factor-common-ends.xq stmt \
  | dotnet trash text --text
```

`run-example.sh` checks all five additional grammars, compares the recursive
outputs with their originals, and parses the sample inputs with ALL(*). It also
rewrites `Nest.g4` in a temporary directory, reparses the result, builds a
native C# parser, and parses [`in2.txt`](in2.txt) using pure SLL:

```sh
bash run-example.sh
```
