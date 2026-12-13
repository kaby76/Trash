using System.Collections.Generic;
using CommandLine;

namespace trinterp;

public class Config
{
    [Option('o', "output-directory", Required = false, HelpText = "Write generated files to this directory instead of a PAX/tar bundle on stdout.")]
    public string OutputDirectory { get; set; }

    [Option('f', "file", Required = false, HelpText = "Read parse tree data from file instead of stdin.")]
    public string File { get; set; }

    [Option("actions-in-interp", Required = false, HelpText = "Append grammar actions and semantic predicates as strings to the .interp file.")]
    public bool ActionsInInterp { get; set; }

    [Option("atn", Required = false, HelpText = "Include one Graphviz .dot file per rule (<grammarName>.<ruleName>.dot) in the output.")]
    public bool Atn { get; set; }

    [Option("atn-combined", Required = false, HelpText = "Include one Graphviz .dot file (<grammarName>.atn.dot) containing all rules.")]
    public bool AtnCombined { get; set; }

    [Option("state-map", Required = false, HelpText = "Append a state-map section to the .interp file mapping each ATN state number to its rule and .g4 line/column. Requires dotnet trash parse -l.")]
    public bool StateMap { get; set; }

    [Option("optimize", Separator = ',', Required = false,
        HelpText = "Comma-separated ATN optimizations to apply: tail-epsilon, merge-sets, none. Default: tail-epsilon,merge-sets.")]
    public IEnumerable<string> Optimize { get; set; } = new[] { "tail-epsilon", "merge-sets" };

    [Option("start-rule", Required = false, HelpText = "Override the default parser start rule from desc.xml or the EOF-terminated rule search.")]
    public string StartRule { get; set; }

    [Option("grammar-name", Required = false, HelpText = "Select the top-level grammar when multiple grammar families are supplied.")]
    public string GrammarName { get; set; }

    [Option("congocc-scans", Required = false, HelpText = "Write CongoCC choice-analysis facts as text instead of compiling .interp files.")]
    public bool CongoCCScans { get; set; }

    [Option("congocc-expand-unicode", Required = false, HelpText = "Expand Unicode property placeholders in a CongoCC grammar read as text from stdin.")]
    public bool CongoCCExpandUnicode { get; set; }

    [Option('v', "verbose", Required = false)]
    public bool Verbose { get; set; }

    [Option("version", Required = false)]
    public string Version { get; set; } = TrashVersioning.ToolVersion.For(typeof(Config));
}
