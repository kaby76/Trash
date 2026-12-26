using System.Diagnostics;
using Xunit;

namespace TrgenTests;

public class TemplateErrorTests
{
    [Theory]
    [InlineData("st.broken.txt", "<if(>")]
    [InlineData("broken.txt.stg", "other() ::= <<text>>")]
    public async Task ReportsSourceAndOutputFileWhenTemplateFails(string templateName, string content)
    {
        var directory = Directory.CreateTempSubdirectory("trgen-template-error-").FullName;
        try
        {
            File.WriteAllText(Path.Combine(directory, "Mini.g4"), "grammar Mini; start: 'a' EOF;");
            File.WriteAllText(Path.Combine(directory, "desc.xml"),
                "<desc><targets>CSharp</targets><entry-point>start</entry-point></desc>");
            var templates = Path.Combine(directory, "templates");
            Directory.CreateDirectory(Path.Combine(templates, "CSharp"));
            File.WriteAllText(Path.Combine(templates, "CSharp", templateName), content);

            var startInfo = new ProcessStartInfo("dotnet")
            {
                WorkingDirectory = directory,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false
            };
            startInfo.Environment["DOTNET_CLI_TELEMETRY_OPTOUT"] = "1";
            startInfo.ArgumentList.Add(typeof(Trash.Program).Assembly.Location);
            startInfo.ArgumentList.Add("--template-sources-directory");
            startInfo.ArgumentList.Add(templates);
            using var process = Process.Start(startInfo);
            Assert.NotNull(process);
            var stdout = process.StandardOutput.ReadToEndAsync();
            var stderr = process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync().WaitAsync(TimeSpan.FromSeconds(90));
            _ = await stdout;
            var error = await stderr;

            Assert.NotEqual(0, process.ExitCode);
            Assert.Contains(templateName, error);
            Assert.Contains("Generated-CSharp/broken.txt", error.Replace('\\', '/'));
            if (templateName.StartsWith("st."))
            {
                Assert.Contains("1:4:", error);
                Assert.Contains("came as a complete surprise", error);
            }
            else
                Assert.Contains("no 'start' template", error);
        }
        finally { Directory.Delete(directory, recursive: true); }
    }
}
