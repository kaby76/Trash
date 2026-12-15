using System.Diagnostics;
using Xunit;

namespace TrgenTests;

public class GalopTargetTests
{
    [Theory]
    [InlineData("Galop", false)]
    [InlineData("*", false)]
    [InlineData("Galop", true)]
    public async Task GeneratesNativeGalopDriverWithGoStyleOptions(string targets, bool splitGrammar)
    {
        var directory = Directory.CreateTempSubdirectory("trgen-galop-").FullName;
        try
        {
            if (splitGrammar)
            {
                File.WriteAllText(Path.Combine(directory, "ExprLexer.g4"),
                    "lexer grammar ExprLexer; ID: [a-z]+; WS: [ \\t\\r\\n]+ -> skip;");
                File.WriteAllText(Path.Combine(directory, "ExprParser.g4"),
                    "parser grammar ExprParser; options { tokenVocab=ExprLexer; } start: ID EOF;");
            }
            else
                File.WriteAllText(Path.Combine(directory, "Expr.g4"),
                    "grammar Expr; start: ID EOF; ID: [a-z]+; WS: [ \\t\\r\\n]+ -> skip;");
            File.WriteAllText(Path.Combine(directory, "desc.xml"),
                $"<desc><targets>{targets}</targets><entry-point>start</entry-point></desc>");

            var startInfo = new ProcessStartInfo("dotnet")
            {
                WorkingDirectory = directory,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false
            };
            startInfo.ArgumentList.Add(typeof(Trash.Program).Assembly.Location);
            startInfo.ArgumentList.Add("-t");
            startInfo.ArgumentList.Add("Galop");
            using var process = Process.Start(startInfo);
            Assert.NotNull(process);
            var output = process.StandardOutput.ReadToEndAsync();
            var error = process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync().WaitAsync(TimeSpan.FromSeconds(90));
            Assert.True(process.ExitCode == 0, await error);
            _ = await output;

            var generated = Path.Combine(directory, "Generated-Galop");
            Assert.True(File.Exists(Path.Combine(generated,
                splitGrammar ? "ExprLexer.g4" : "Expr.g4")));
            var driver = File.ReadAllText(Path.Combine(generated, "Test.go"));
            Assert.Contains("ExprLex(src)", driver);
            Assert.Contains("ParseStart_(tokens)", driver);
            Assert.Contains("go 1.27", File.ReadAllText(Path.Combine(generated, "go.mod")));
            Assert.Contains("case \"-x\"", driver);
            Assert.Contains("case \"--per-file\"", driver);
            Assert.Contains("case \"--perf\"", driver);
            Assert.Contains("case \"-tree\"", driver);
            Assert.Contains("case \"-tokens\"", driver);
            var shellBuild = File.ReadAllText(Path.Combine(generated, "build.sh"));
            var powershellBuild = File.ReadAllText(Path.Combine(generated, "build.ps1"));
            Assert.True(File.Exists(Path.Combine(generated, "fold-ascii-case.xq")));
            Assert.Contains("dotnet trash xquery -q fold-ascii-case.xq", shellBuild);
            Assert.Contains("dotnet trash xquery -q fold-ascii-case.xq", powershellBuild);
            if (splitGrammar)
            {
                Assert.Matches(@"(?m)^dotnet trash wdog -t 420 ""\$GALOP"" -o \. -package main[ \t]+""ExprLexer\.g4""[ \t]+""ExprParser\.g4""[ \t]*\r?$", shellBuild);
                Assert.Matches(@"(?m)^& dotnet trash wdog -t 420 \$galop -o \. -package main[ \t]+""ExprLexer\.g4""[ \t]+""ExprParser\.g4""[ \t]*\r?$", powershellBuild);
            }
        }
        finally { Directory.Delete(directory, recursive: true); }
    }
}
