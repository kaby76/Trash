using System.Diagnostics;
using System.Formats.Tar;
using Xunit;

namespace TrgenTests;

public class BinarySourceCopyTests
{
    [Fact]
    public async Task GeneratedTargetPreservesTarBytes()
    {
        var root = Path.Combine(Path.GetTempPath(), "trgen-binary-" + Guid.NewGuid().ToString("N"));
        var grammarDirectory = Path.Combine(root, "grammar");
        var outputDirectory = Path.Combine(root, "output");
        Directory.CreateDirectory(grammarDirectory);

        try
        {
            File.WriteAllText(Path.Combine(grammarDirectory, "G.g4"),
                "grammar G; root : ID EOF; ID : [a-z]+; WS : [ \\t\\r\\n]+ -> skip;");
            var archive = Path.Combine(grammarDirectory, "samples.tar");
            using (var file = File.Create(archive))
            using (var writer = new TarWriter(file, TarEntryFormat.Pax))
            {
                var payload = new byte[] { 0, 0x80, 0xff, 0x1a, 0x0a, 0x00 };
                var entry = new PaxTarEntry(TarEntryType.RegularFile, "binary.dat")
                {
                    DataStream = new MemoryStream(payload)
                };
                writer.WriteEntry(entry);
            }

            var startInfo = new ProcessStartInfo("dotnet")
            {
                WorkingDirectory = grammarDirectory,
                RedirectStandardOutput = true,
                RedirectStandardError = true,
                UseShellExecute = false
            };
            startInfo.ArgumentList.Add(typeof(Trash.Program).Assembly.Location);
            startInfo.ArgumentList.Add("-t");
            startInfo.ArgumentList.Add("CSharp");
            startInfo.ArgumentList.Add("-o");
            startInfo.ArgumentList.Add(outputDirectory + Path.DirectorySeparatorChar);

            using var process = Process.Start(startInfo);
            Assert.NotNull(process);
            var stdoutTask = process.StandardOutput.ReadToEndAsync();
            var stderrTask = process.StandardError.ReadToEndAsync();
            await process.WaitForExitAsync().WaitAsync(TimeSpan.FromSeconds(90));
            _ = await stdoutTask;
            Assert.True(process.ExitCode == 0, await stderrTask);

            var copied = Path.Combine(outputDirectory, "Generated-CSharp", "samples.tar");
            Assert.Equal(File.ReadAllBytes(archive), File.ReadAllBytes(copied));
            using var reader = new TarReader(File.OpenRead(copied));
            Assert.Equal("binary.dat", reader.GetNextEntry()?.Name);
        }
        finally
        {
            Directory.Delete(root, recursive: true);
        }
    }
}
