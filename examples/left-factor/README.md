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

The query operates on the ANTLR4 parse tree and checks every parser rule. It
handles an adjacent pair of alternatives with the same first **atom**, even
when the rule has more alternatives. It factors the longest common prefix and
then the longest nonoverlapping common suffix. It makes the differing middle optional when one alternative
has no middle, or groups two nonempty middles as alternatives. Each invocation
factors at most one pair per rule. It follows leading parser-rule references
and skips left-recursive rules, including ANTLR4's operator rules such as
`expression` in `grammars-v4/java/java/JavaParser.g4`. It also
leaves alternatives with actions, predicates, labels, or grouped elements
unchanged. Review the output before applying it to a larger grammar; this
example does not prove equivalence for arbitrary grammar constructs.

For example, in `hals.g4` the last two `primary` alternatives become
`pre_primary ( qualifier )?`; the first three alternatives stay in place.
The query also factors simple right-recursive alternatives. Its left-recursion
check examines leading rule references, so review grammars with nullable or
grouped prefixes manually.

In `Nest.g4`, this also changes
`ID '(' args ')' | ID '(' args ')' '.' ID` into
`ID '(' args ')' ( '.' ID )?`. The earlier version factored only `ID`,
leaving the shared call syntax inside a choice.

The additional small grammars exercise distinct cases:

| Grammar | Rule | Expected result |
| --- | --- | --- |
| [`CookieBefore.g4`](grammars/CookieBefore.g4) | `avPair` | Optional `= value`, like the already factored `av_pair` in grammars-v4's `cookie` grammar. |
| [`AbnfBefore.g4`](grammars/AbnfBefore.g4) | `rule_` | Shared `ID` prefix and `ID NEWLINE` suffix around the `=` and `=/` choice. |
| [`ChoiceBefore.g4`](grammars/ChoiceBefore.g4) | `command` | Two nonempty middles selecting `STRING` or `ID`. |
| [`MultiRules.g4`](grammars/MultiRules.g4) | `assignment`, `command`, `recursive` | One query invocation factors all three rules, including the right-recursive rule. |
| [`HalsPrimary.g4`](grammars/HalsPrimary.g4) | `primary` | Five alternatives; the final two become `pre_primary qualifier?`. |
| [`DirectLeftExpr.g4`](grammars/DirectLeftExpr.g4) | `expr` | Direct left recursion; no rewrite. |

These are self-contained teaching grammars, not copies of grammars-v4. The
left-recursive case demonstrates the guard; the query does not try to alter
ANTLR4's precedence and associativity handling for recursive rules.

Generate the rewritten grammar as a text stream:

```sh
dotnet trash parse -t ANTLRv4 Nest.g4 \
  | dotnet trash xquery -q factor-common-ends.xq \
  | dotnet trash text --text
```

`run-example.sh` checks the additional grammars, compares the left-recursive
output with its original, and parses the sample inputs with ALL(*). It also
rewrites `Nest.g4` in a temporary directory, reparses the result, builds a
native C# parser, and parses [`in2.txt`](in2.txt) using pure SLL:

```sh
bash run-example.sh
```
