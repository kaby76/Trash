using CommandLine;
using CommandLine.Text;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text.Json;

namespace Trash;

class Program
{
    public string SetupFfn = ".trwdog.rc";

    static void Main(string[] args)
    {
        try
        {
            new Program().MainInternal(args);
        }
        catch (Exception e)
        {
            System.Console.Error.WriteLine(e.ToString());
            Environment.ExitCode = 1;
            System.Console.Out.WriteLine();
            System.Console.Out.Flush();
            System.Console.Out.Close();
        }
    }

    void DisplayHelp<T>(ParserResult<T> result, IEnumerable<Error> errs)
    {
        HelpText helpText = null;
        if (errs.IsVersion()) //check if error is version request
            helpText = HelpText.AutoBuild(result);
        else
        {
            helpText = HelpText.AutoBuild(result, h =>
            {
                h.AdditionalNewLineAfterOption = false;
                h.Heading = $"trwdog {TrashVersioning.ToolVersion.For(typeof(Program))}";
                h.Copyright = "Copyright (c) 2026 Ken Domino"; //change copyright text
                h.AddPreOptionsText(new Command().Help());
                return HelpText.DefaultParsingErrorsHandler(result, h);
            }, e => e);
        }

        Console.WriteLine(helpText);
    }

    public void MainInternal(string[] args)
    {
        // Find point in sequence of args and split options from program.
        var divide = 0;
        for (int i = 0; i < args.Length; ++i, divide = i)
        {
            var arg = args[i];
            // Unix absolute paths begin with '/', so only '-' introduces an option.
            if (arg.StartsWith("-", StringComparison.Ordinal))
            {
                if (arg.ToLower() == "--timeout" || arg.ToLower() == "-t")
                    ++i;
                continue;
            }
            else
            {
                break;
            }
        }

        var command = args.Skip(divide).ToArray();
        var opts = new string[divide];
        Array.Copy(args, opts, divide);
        var config = new Config();

        // Get default from OS, or just default.
        config.Timeout = 300;

        // Get any defaults from ~/.trwdog.rc
        var home = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
        if (System.IO.File.Exists(home + Path.DirectorySeparatorChar + SetupFfn))
        {
            var jsonString = System.IO.File.ReadAllText(home + Path.DirectorySeparatorChar + SetupFfn);
            var o = JsonSerializer.Deserialize<Config>(jsonString);
            var ty = typeof(Config);
            foreach (var prop in ty.GetProperties())
            {
                if (prop.GetValue(o, null) != null)
                {
                    prop.SetValue(config, prop.GetValue(o, null));
                }
            }
        }

        var result = new CommandLine.Parser().ParseArguments<Config>(opts);
        bool stop = false;
        result.WithNotParsed(
            errs =>
            {
                if (errs.Any(x => x.GetType() == typeof(VersionRequestedError)))
                {
                    System.Console.Out.WriteLine(config.Version);
                }
                else if (errs.Any(x => x.GetType() == typeof(HelpRequestedError)))
                {
                    DisplayHelp(result, errs);
                }
                else
                {
                    System.Console.Error.WriteLine("Error parsing command line: " + errs);
                }
                stop = true;
            });
        if (stop) return;
        result.WithParsed(o =>
        {
            var ty = typeof(Config);
            foreach (var prop in ty.GetProperties())
            {
                if (prop.GetValue(o, null) != null)
                {
                    prop.SetValue(config, prop.GetValue(o, null));
                }
            }
        });
        new Command().Execute(config, command);
    }
}
