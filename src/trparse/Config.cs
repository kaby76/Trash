using CommandLine;
using System.Collections.Generic;

namespace Trash;

public class Config
{
    [Value(0)] public IEnumerable<string> Files { get; set; }

    [Option('d', "dll", Required = false, HelpText = "Search for parser in dll with this specified name.")]
    public string Dll { get; set; } = "Test";

    [Option("no-prs", Required = false, HelpText = "Output parse errors only. No parsing result sets.")]
    public bool NoParsingResultSets { get; set; }

    [Option("no-output", Required = false,
        HelpText = "Parse inputs and build parse trees, but do not write parsing results to stdout. Performance and error diagnostics are still written to stderr.")]
    public bool NoOutput { get; set; }

    [Option("fmt", Required = false, HelpText = "Output formatted parsing results set.")]
    public bool Format { get; set; }

    [Option('g', "encoding", Required = false, HelpText = "Set the encoding for the grammar.")]
    public string Encoding { get; set; }

    [Option("group", Required = false, HelpText = "Group by file name.")]
    public bool GroupBy { get; set; }

    [Option('i', "input", Required = false, HelpText = "Parse input string.")]
    public string Input { get; set; }

    [Option('l', "line", Required = false, HelpText = "Include line/column information in parse tree.")]
    public bool LineNumbers { get; set; }

    [Option('p', "parser", Required = false,
        HelpText = "Location of pre-built parser (aka the trgen Generated/ directory)")]
    public string ParserLocation { get; set; }

    [Option('q', "quiet", Required = false, Default = false, HelpText = "Do not output anything; only set error code.")]
    public bool Quiet { get; set; }

    [Option("perf", Required = false,
        HelpText = "Write the complete aggregate performance summary to stderr.")]
    public bool PerformanceSummary { get; set; }

    [Option("per-file", Required = false,
        HelpText = "Write one performance line per input file to stderr.")]
    public bool PerFilePerformance { get; set; }

    [Option("timeout", Required = false, Default = 0,
        HelpText = "Maximum wall-clock seconds per input file; kill a timed-out parse and continue with the next file. Requires bundle output (the default). Zero disables the limit.")]
    public int TimeoutSeconds { get; set; }

    [Option('t', "type", Required = false, HelpText = "Override type of parse. Use 'gen' to force the local Generated-CSharp parser regardless of file extension. Other values: G4X, ANTLRv4, ANTLRv3, ANTLRv2, Bison, Lark, rex, pegen_v3_10, LBNF, W3CEBNF, Xtext, Javacc, CongoCC, ABNF, Iso14977, Pegjs, Pest, Grammophone, Princeton.")]
    public string Type { get; set; }

    [Option('v', "verbose", Required = false)]
    public bool Verbose { get; set; }

    [Option("version", Required = false)]
    public string Version { get; set; } = TrashVersioning.ToolVersion.For(typeof(Config));

    [Option('x', Required = false, HelpText = "Read input file names from stdin.")]
    public bool ReadFileNameStdin { get; set; }

    [Option("bundle-glob", Required = false,
        HelpText = "Read a PAX/tar bundle from stdin, parse members matching this glob, and preserve all input members in the output bundle. Use -L for interpreted parsing.")]
    public string BundleGlob { get; set; }

    [Option("xf", Required = false, HelpText = "Read input file names from file provided on command line.")]
    public string ReadFileNameFile { get; set; }

    [Option("pinterp", Required = false, HelpText = "Path to parser .interp file for ATN-based parsing.")]
    public string PInterp { get; set; }

    [Option("linterp", Required = false, HelpText = "Path to lexer .interp file for ATN-based parsing.")]
    public string LInterp { get; set; }

    [Option("start-rule", Required = false,
        HelpText = "Parser rule name to use as the start rule for interp parsing (overrides the .interp default).")]
    public string StartRule { get; set; }

    [Option('L', "lib", Required = false, HelpText = "Directory to search for .interp files (resolves relative --pinterp / --linterp paths). Without -L, --allstar reads a PAX/tar interpreter bundle from stdin.")]
    public string Lib { get; set; }

    [Option("allstar", Required = false, HelpText = "Use ALL(*) interpreter parsing. Without -L, read .interp files from a PAX/tar bundle on stdin.")]
    public bool AllStar { get; set; }

    [Option("earley", Required = false, HelpText = "Use Earley interpreter parsing instead of the default ALL(*). Without -L, read .interp files from a PAX/tar bundle on stdin.")]
    public bool Earley { get; set; }

    [Option("sll", Required = false,
        HelpText = "Use SLL prediction without full-context LL fallback (generated/built-in parsers or ALL(*) interpreter).")]
    public bool Sll { get; set; }

    [Option("indirect-left-recursion", Required = false,
        HelpText = "Allow indirect left recursion in ALL(*) interp grammars. Uses fixed-point rule evaluation and reconstructs the grammar-rule parse tree.")]
    public bool IndirectLeftRecursion { get; set; }

    [Option("context-aware-lexing", Required = false,
        HelpText = "For ALL(*) interp parsing, prefer lexer tokens valid in the current parser context; fall back to normal ANTLR lexing when none match.")]
    public bool ContextAwareLexing { get; set; }

    [Option("xquery-hooks", Required = false,
        HelpText = "JSON manifest of XQuery4 lexer predicates and parser-rule entry/exit hooks for ALL(*) interpreter parsing.")]
    public string XQueryHooks { get; set; }

    [Option("lexer-stats", Required = false,
        HelpText = "Write observed interp lexer-overlap statistics to stderr.")]
    public bool LexerStats { get; set; }

    [Option("lexer-overlaps", Required = false,
        HelpText = "Write details of observed interp lexer-rule overlaps to stderr (implies --lexer-stats).")]
    public bool LexerOverlaps { get; set; }

    [Option("parser-stats", Required = false,
        HelpText = "Write interpreted ALL(*) parser prediction and traversal statistics to stderr.")]
    public bool ParserStats { get; set; }

    [Option("no-shared-parser-dfa", Required = false,
        HelpText = "Do not reuse learned ALL(*) parser DFA states across input files.")]
    public bool NoSharedParserDfa { get; set; }

    [Option("parser-dfa-cache-states", Required = false, Default = 100000,
        HelpText = "Maximum learned states retained in the shared ALL(*) parser DFA cache.")]
    public int ParserDfaCacheStates { get; set; } = 100_000;

    [Option("parser-dfa-cache-mb", Required = false, Default = 64,
        HelpText = "Approximate memory budget in MiB for the shared ALL(*) parser DFA cache.")]
    public int ParserDfaCacheMegabytes { get; set; } = 64;

    [Option("interp-timings", Required = false,
        HelpText = "Write .interp loading, ATN deserialization, lexing, parsing, and tree-building timings to stderr.")]
    public bool InterpTimings { get; set; }

    [Option("write-dfa-cache", Required = false,
        HelpText = "Add learned interpreter DFA data and the .interp tables to the output PAX/tar bundle.")]
    public bool WriteDfaCache { get; set; }

    [Option("write-dfa-cache-file", Required = false,
        HelpText = "Also write the learned interpreter DFA data to a standalone file.")]
    public string WriteDfaCacheFile { get; set; }

    [Option("dfa-dot", Required = false,
        HelpText = "After ALL(*) parsing, write learned parser-decision and lexer-mode DFA graphs as .dot files in this directory.")]
    public string DfaDotDirectory { get; set; }

    [Option("bundle", Required = false, HelpText = "Write an ordinary POSIX PAX artifact bundle to stdout (the default).")]
    public bool Bundle { get; set; } = true;

    [Option("base-directory", Required = false, HelpText = "Base directory removed from input paths in bundle member names.")]
    public string BaseDirectory { get; set; }
}
