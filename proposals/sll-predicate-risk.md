# Proposal: detect and refactor costly pure-SLL decisions

## Purpose

Identify ANTLR4 parser decisions that become very slow in pure SLL mode when
semantic predicates occur inside a shared, recursively nestable prefix. Report
the responsible decision and suggest a safe grammar refactoring where possible.
Use grammar analysis to find candidates and the grammar's input corpus to
measure them. A static warning is not a claim that every input will be slow.

This proposal describes future work. No command or rewrite described below is
implemented by this document.

## Reproducible example

The current experiment is in `~/temp/nest/Generated-CSharp`. Preserve it as a
checked-in example when implementation begins; that temporary directory may
disappear. The important parts of `Nest.g4` are:

```antlr
grammar Nest;

@parser::members {
    private bool IsFunction() => true;
}

stmt
    : expr '=' expr EOF
    | expr EOF
    ;

expr
    : {IsFunction()}? ID '(' args ')'
    | ID '(' args ')'
    | ID '(' args ')' '.' ID
    | ID '(' args ')' '!' ID
    | ID
    | INT
    ;

args : expr (',' expr)* ;
ID  : [a-zA-Z]+ ;
INT : [0-9]+ ;
WS  : [ \t\r\n]+ -> skip ;
```

Representative inputs are `Pair(Pair(Pair(Pair(Pair(x, 1), 2), 3), 4), 5)`
and the corresponding ten-level input ending in `, 10)`. Both are accepted.
The two plain `ID '(' args ')'` forms remain syntactically competing even if
the predicate is removed. The predicate changes the prediction work, not the
presence of a shared prefix. `IsFunction()` returning `true` does not let the
runtime treat its predicate as a compile-time constant.

Observed on the generated C# driver (`net11.0`; times vary by machine):

| Grammar and mode | Ten-level input |
| --- | ---: |
| Predicate present, `--sll` | about 20 seconds |
| Predicate present, default LL | about 0.1 seconds |
| Predicate removed, `--sll` | about 0.07 seconds |
| Predicate retained, `stmt : expr ('=' expr)? EOF`, `--sll` | about 0.07 seconds |

With profiling corrected to preserve SLL mode, decision 0 (`stmt`) used about
20 seconds; decision 1 (`expr`) used about 0.006 seconds. In default LL mode,
decision 1 fell back to full context ten times, while decision 0 finished in
about 0.02 seconds. The expensive pure-SLL prediction was therefore the
*outer* `stmt` choice, not execution of `IsFunction()` or the ordinary `expr`
decision.

At one token position, decision 0 held only 24-36 ATN configurations and 83
distinct prediction-context graph nodes, but those contexts represented
12,582,912 paths across the configurations. One invocation of
`PredictionMode.HasSLLConflictTerminatingPrediction(SLL, configs)` took about
4.5 seconds and returned `false`, so prediction continued. The corresponding
LL-mode transition took less than one millisecond. These are diagnostic
observations, not thresholds for tests.

The local ANTLR C# source to inspect is:

- `C:/Users/Kenne/Documents/GitHub/antlr4/runtime/CSharp/src/Parser.cs`:
  setting `Profile = true` replaces the simulator.
- `.../Atn/PredictionMode.cs`:
  `HasSLLConflictTerminatingPrediction` makes a copy without predicate
  contexts in pure SLL mode and merges prediction contexts.
- `.../Atn/ATNConfigSet.cs` and `.../Atn/PredictionContext.cs`:
  adding a configuration merges contexts; equality and merge operations can
  repeatedly traverse paths represented compactly by a graph.

This explains why a small, roughly linear-size context graph can still cause
large work in the conflict check. The `stmt` refactoring places the decision
after the first `expr`, avoiding prediction through the entire nested value.

## What a grammar-only check can say

The static analyzer should report a **risk candidate** when all of these hold:

1. A parser decision has two or more alternatives with a common leading
   sequence, including a shared parser-rule reference. For `stmt`, both begin
   with `expr`.
2. The distinguishing suffix is reached only after that shared sequence.
   For `stmt`, the distinction is `=` versus `EOF`.
3. The shared sequence can consume recursively nested input. Follow rule
   references and compute strongly connected components, not just direct
   self-reference. Here `expr -> args -> expr` supplies nesting.
4. A semantic predicate is reachable while predicting the shared sequence.
   Report its source rule and location; do not attempt to evaluate target
   language code statically.

Start with an exact common-prefix match of grammar elements. Later analysis
may use nullable/FIRST information to recognize equivalent prefixes that are
not textually identical. Rank candidates higher when the shared rule is
recursive and a trailing token forces lookahead past it. Include a compact
explanation, for example: `stmt alternatives 1 and 2 share expr; expr is
recursive through args and contains a semantic predicate; factor expr before
choosing the suffix`.

This check cannot guarantee runtime behavior. Predicate bodies can inspect
arbitrary parser state; the input corpus determines nesting; DFA state and
cache warmup affect timings. It must also avoid reporting a proven
"exponential grammar" merely because a predicate and recursion coexist.

## Corpus-based confirmation

Use the generated native parser for the target runtime under investigation.
Trash's ALL(*) interpreter has its own SLL implementation, and
`--parser-stats` currently reports that interpreter, so it is not a substitute
for measuring ANTLR's C# `ParserATNSimulator` here.

The existing `dotnet trash parse` options already allow a first pass with a
generated parser directory (`-p`), pure SLL (`--sll`), per-file timings
(`--per-file`), and a per-file watchdog (`--timeout`). A proposed example
invocation from the grammar directory is:

```sh
dotnet trash parse -p ./Generated-CSharp --sll --per-file --no-output \
  --timeout 10 examples/*.txt
dotnet trash parse -p ./Generated-CSharp --per-file --no-output \
  --timeout 10 examples/*.txt
```

`--timeout` currently requires bundle output, which is the default; scripts
must not request text-only output while using it. The watchdog is for finding
pathological cases, not precise timing, because process isolation changes
startup and DFA-cache behavior. For comparison measurements, repeat each
mode in separate processes, control corpus order and warmup, and distinguish
parse time from process and output time. Check success/failure and resulting
trees as well as timing: pure SLL can choose a different alternative.

Add an opt-in **native decision report** to `trparse` for generated C#
parsers, perhaps `--native-decision-stats` (proposed name). For each decision,
record its number, enclosing rule, invocation count, total prediction time,
maximum lookahead, ATN/DFA transitions, predicate evaluations, and full-LL
fallback count. Summarize the slowest decisions and retain per-file provenance.
Keep diagnostics on stderr so the normal PAX/tar output remains pipeable.
The C# runtime's `DecisionInfo` supplies most of these counters. Rule mapping
comes from the parser ATN and generated parser rule names; verify that a
decision inside a block maps to its enclosing rule rather than assuming its
decision number equals a rule number.

**Fix profiling order first.** Both `src/trgen/templates/CSharp/st.Test.cs` and
the generated `Test.cs` currently set `PredictionMode.SLL` before
`parser.Profile = true`. The latter installs a new simulator with its default
mode, making `--sll -profile` misleading. Set `Profile = true` first, then set
the new interpreter's mode to SLL. In `trparse`, install native profiling
after `SetupParse2` and set SLL on the resulting interpreter before `Parse2`.
Test the effective mode rather than only the command-line flag.

An optional diagnostic probe can time
`HasSLLConflictTerminatingPrediction` and count prediction-context paths,
using a memoized graph walk. Keep this behind an explicit diagnostic flag;
it is too intrusive for normal performance measurements. The first public
report should rely on the runtime's decision counters and elapsed time.

Flag a performance regression when repeated SLL runs are both materially
slower in absolute time and much slower than LL, or hit a timeout. Thresholds
should be configurable and reported as measurements, not used as a brittle
CI pass/fail gate. A grammar with no deep test inputs may pass the corpus
check while still carrying a static warning.

## Refactoring suggestion and safety

For the example, factor the common rule reference and preserve `EOF`:

```antlr
stmt : expr ('=' expr)? EOF ;
```

The general candidate transformation is `P S1 | P S2` to `P (S1 | S2)`.
When one suffix is empty, `P A | P` may become `P A?`. Implement a first
automatic pass only when the prefix elements are structurally identical and
moving them cannot cross actions, predicates, alternative labels, captures,
or rule options. Retain comments and formatting where possible. Emit a
suggestion with a before/after diff before attempting a broad rewrite.

The rewrite must not silently change parse-tree contracts. ANTLR context
subclasses, labels, listener callbacks, actions, predicate visibility, error
recovery, and ambiguity ordering can depend on alternative structure. A
refactoring that is language-equivalent may still require user review if it
changes those effects. For the restricted example, compare parse success,
tree output, and `.trq` assertions on positive and negative inputs before
accepting the rewrite.

## Proposed implementation sequence

1. Add `examples/sll-predicate-factor/` with the checked-in grammar, nested
   inputs at several depths, a factored variant, a predicate-free control,
   and a script that builds and compares generated C# parsers. Document the
   measured behavior without asserting machine-specific elapsed times.
2. Correct `--sll -profile` in the C# driver template and test that a
   profiled SLL run reports no LL fallback while preserving pure-SLL timing
   behavior. Include a test that would have caught the old setup order.
3. Add native per-decision statistics to `trparse`; verify that the example
   names `stmt` as the dominant decision. Keep the existing ALL(*)
   `--parser-stats` behavior separate and clearly documented.
4. Build a static candidate finder over parsed ANTLR4 grammar models. Begin
   with exact common prefixes, recursive-reference reachability, and
   predicate reachability. Report source locations and a proposed factor.
5. Implement the restricted rewrite as an optional XQuery4 transform or
   dedicated grammar-model transform, whichever preserves trivia and rule
   structure more reliably. Refuse unsupported constructs with a reason.
6. Run the corpus before and after transformation. Verify errors and parse
   trees, then compare SLL timings in controlled runs. Add tests for safe
   rewrites and for cases that must only produce a warning.

For automated tests, assert structural reports, selected decision numbers,
tree equivalence, and successful termination. Do not assert a fixed speedup
factor in CI. Keep the ten-level input as a manual performance regression
case with a watchdog so it cannot stall a test job.

## Open design questions

- Should native decision statistics be a new `trparse` option or an extension
  of `--parser-stats` that dispatches by parser backend? The output must label
  its backend either way.
- Should the first static finder be an XQuery4 example, a reusable Trash
  command, or both? XQuery4 is suited to exact syntax patterns; recursive
  reachability and nullable/FIRST calculations may be clearer in C#.
- Should factoring preserve the original alternative contexts by generating
  a helper rule, or should the first version only suggest an inline rewrite?
- How should the corpus runner store timings and decision reports in a
  PAX/tar workflow without changing ordinary parse output?

