using System.Formats.Tar;
using System.Text;
using Xunit;

namespace TrgenTests;

public class BundleStopAfterTests
{
    [Fact]
    public void StopAfterMatchingPaxMemberDoesNotReadTrailingArchive()
    {
        var name = "src/" + string.Concat(Enumerable.Repeat("nested/", 15)) + "Last.java";
        using var archive = new MemoryStream();
        using (var writer = new TarWriter(archive, TarEntryFormat.Pax, leaveOpen: true))
        {
            var entry = new PaxTarEntry(TarEntryType.RegularFile, name)
            {
                DataStream = new MemoryStream(Encoding.UTF8.GetBytes("last"))
            };
            writer.WriteEntry(entry);
        }

        var data = archive.ToArray();
        var lastNonzero = Array.FindLastIndex(data, value => value != 0);
        var end = (lastNonzero / 512 + 1) * 512;
        using var malformed = new MemoryStream();
        malformed.Write(data, 0, end);
        malformed.Write(Enumerable.Repeat((byte)'X', 512).ToArray());

        var seen = new List<string>();
        malformed.Position = 0;
        BundleInput.Read(malformed, "src/**/*.java", name, (member, body) =>
        {
            seen.Add(member + ":" + body);
        });
        Assert.Equal(new[] { name + ":last" }, seen);

        malformed.Position = 0;
        Assert.Throws<InvalidDataException>(() =>
            BundleInput.Read(malformed, "src/**/*.java", null, (_, _) => { }));
    }
}
