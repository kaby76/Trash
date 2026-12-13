using System;
using System.Reflection;

namespace TrashVersioning;

// Compiled into each tool so its displayed version comes from that tool's
// assembly, including when the dispatcher runs a sub-tool in another process.
internal static class ToolVersion
{
    internal static string For(Type toolType)
    {
        var assembly = toolType.Assembly;
        var informationalVersion =
            assembly.GetCustomAttribute<AssemblyInformationalVersionAttribute>()?.InformationalVersion;
        if (!string.IsNullOrEmpty(informationalVersion))
        {
            var metadataStart = informationalVersion.IndexOf('+');
            return metadataStart < 0
                ? informationalVersion
                : informationalVersion[..metadataStart];
        }

        return assembly.GetName().Version?.ToString(3) ?? "0.0.0";
    }
}
