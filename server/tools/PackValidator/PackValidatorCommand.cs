using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Tools.PackValidator;

public static class PackValidatorCommand
{
    public const int Valid = 0;

    public const int Invalid = 1;

    public const int UsageError = 2;

    public static string Usage =>
        "Usage: opentrpg-pack-validate <pack.json> [--requires <pack.json>...]\n"
        + "       opentrpg-pack-validate --schema [<out.json>]\n"
        + $"Validates a D&D 5e content pack (format {StandalonePackValidator.FormatVersion}) against the embedded SRD 5.1 base pack "
        + "and the packs it requires, without a server. Exit code 0: valid, 1: errors, 2: usage or file error.";

    public static async Task<int> RunAsync(IReadOnlyList<string> args, TextWriter output, TextWriter error)
    {
        if (args.Count > 0 && args[0] == "--schema")
        {
            return await SchemaAsync(args, output, error);
        }

        if (!TryParse(args, out var pack, out var requires))
        {
            await error.WriteLineAsync(Usage);
            return UsageError;
        }

        foreach (var file in requires.Append(pack))
        {
            if (!File.Exists(file))
            {
                await error.WriteLineAsync($"{file}: file not found.");
                return UsageError;
            }
        }

        var validator = await StandalonePackValidator.CreateAsync();
        foreach (var file in requires)
        {
            var errors = await ValidateAsync(validator, file);
            if (errors.Count > 0)
            {
                foreach (var line in errors)
                {
                    await output.WriteLineAsync($"{file}: {line}");
                }

                return Invalid;
            }
        }

        var packErrors = await ValidateAsync(validator, pack);
        foreach (var line in packErrors)
        {
            await output.WriteLineAsync(line);
        }

        if (packErrors.Count > 0)
        {
            return Invalid;
        }

        await output.WriteLineAsync($"{pack}: valid.");
        return Valid;
    }

    private static async Task<IReadOnlyList<string>> ValidateAsync(StandalonePackValidator validator, string file)
    {
        await using var stream = File.OpenRead(file);
        return await validator.AddAsync(stream);
    }

    private static async Task<int> SchemaAsync(IReadOnlyList<string> args, TextWriter output, TextWriter error)
    {
        if (args.Count > 2)
        {
            await error.WriteLineAsync(Usage);
            return UsageError;
        }

        var schema = StandalonePackSchema.Generate();
        if (args.Count == 2)
        {
            await File.WriteAllTextAsync(args[1], schema);
        }
        else
        {
            await output.WriteAsync(schema);
        }

        return Valid;
    }

    private static bool TryParse(IReadOnlyList<string> args, out string pack, out List<string> requires)
    {
        pack = string.Empty;
        requires = [];
        var readingRequires = false;
        foreach (var arg in args)
        {
            if (arg == "--requires")
            {
                readingRequires = true;
            }
            else if (arg.StartsWith("--", StringComparison.Ordinal))
            {
                return false;
            }
            else if (readingRequires)
            {
                requires.Add(arg);
            }
            else if (pack.Length == 0)
            {
                pack = arg;
            }
            else
            {
                return false;
            }
        }

        return pack.Length > 0;
    }
}
