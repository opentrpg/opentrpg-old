using System.Globalization;
using System.Reflection;
using System.Resources;
using System.Text.RegularExpressions;
using System.Xml.Linq;

namespace OpenTrpg.Core.Api.Tests.Localization;

public sealed partial class StringCatalogTests
{
    private const string PendingList = "server/tests/OpenTrpg.Core.Api.Tests/Localization/pending-text.txt";

    private static readonly string Root = FindRoot();

    public static TheoryData<string> Projects()
    {
        var data = new TheoryData<string>();
        foreach (var project in CatalogProjects())
        {
            data.Add(Path.GetRelativePath(Root, project));
        }

        return data;
    }

    [Theory]
    [MemberData(nameof(Projects))]
    public void Both_catalogs_hold_the_same_keys(string project)
    {
        var english = Read(Path.Combine(Root, project, "Resources", "Strings.resx"));
        var spanish = Read(Path.Combine(Root, project, "Resources", "Strings.es.resx"));

        Assert.Equal(english.Keys.Order(StringComparer.Ordinal), spanish.Keys.Order(StringComparer.Ordinal));
        Assert.All(spanish, entry => Assert.False(string.IsNullOrWhiteSpace(entry.Value), entry.Key));
    }

    [Theory]
    [MemberData(nameof(Projects))]
    public void Every_key_is_used(string project)
    {
        var directory = Path.Combine(Root, project);
        var code = string.Join('\n', SourceFiles(directory).Select(File.ReadAllText));
        var unused = Read(Path.Combine(directory, "Resources", "Strings.resx")).Keys
            .Where(key => !Regex.IsMatch(code, $@"\bStrings\.{key}\b"))
            .ToList();

        Assert.Empty(unused);
    }

    [Theory]
    [MemberData(nameof(Projects))]
    public void The_spanish_catalog_is_deployed(string project)
    {
        var name = Path.GetFileName(project);
        var assembly = Assembly.Load(name);
        var manager = new ResourceManager($"{name}.Resources.Strings", assembly);
        var spanish = Read(Path.Combine(Root, project, "Resources", "Strings.es.resx"));

        Assert.All(spanish, entry => Assert.Equal(entry.Value, manager.GetString(entry.Key, new CultureInfo("es"))));
    }

    [Fact]
    public void Fixed_files_keep_no_loose_user_facing_text()
    {
        var baseline = File.ReadAllLines(Path.Combine(Root, "scripts", "rules-baseline", "server.txt"))
            .Select(line => line[(line.IndexOf(' ', StringComparison.Ordinal) + 1)..]);
        var listed = File.ReadAllLines(Path.Combine(Root, PendingList)).Where(line => line.Length > 0).ToHashSet(StringComparer.Ordinal);
        var loose = SourceFiles(Path.Combine(Root, "server", "src"))
            .Select(file => Path.GetRelativePath(Root, file).Replace('\\', '/'))
            .Where(file => !file.Contains("/Migrations/", StringComparison.Ordinal))
            .Where(file => File.ReadLines(Path.Combine(Root, file)).Any(line => LooseText().IsMatch(line)))
            .ToHashSet(StringComparer.Ordinal);

        Assert.Empty(loose.Except(listed).Except(baseline).Order(StringComparer.Ordinal));
        Assert.Empty(listed.Except(loose).Order(StringComparer.Ordinal));
    }

    [GeneratedRegex("""
        "[^"\n]*[áéíóúüñÁÉÍÓÚÜÑ¿¡][^"\n]*"|\.WithMessage\(\s*\$?"|(App|Domain)Exception\.(?!Validation\b)\w+\(\s*\$?"|AppException\.Validation\(\s*"[^"]*"\s*,\s*\$?"
        """)]
    private static partial Regex LooseText();

    private static Dictionary<string, string> Read(string path) =>
        XDocument.Load(path).Root!.Elements("data")
            .ToDictionary(d => (string)d.Attribute("name")!, d => (string?)d.Element("value") ?? string.Empty, StringComparer.Ordinal);

    private static IEnumerable<string> CatalogProjects() =>
        Directory.EnumerateFiles(Path.Combine(Root, "server"), "Strings.resx", SearchOption.AllDirectories)
            .Select(file => Path.GetDirectoryName(Path.GetDirectoryName(file))!)
            .Where(project => !IsBuildOutput(project))
            .Order(StringComparer.Ordinal);

    private static IEnumerable<string> SourceFiles(string directory) =>
        Directory.EnumerateFiles(directory, "*.cs", SearchOption.AllDirectories).Where(file => !IsBuildOutput(file));

    private static bool IsBuildOutput(string path)
    {
        var parts = path.Split(Path.DirectorySeparatorChar);
        return parts.Contains("bin") || parts.Contains("obj");
    }

    private static string FindRoot()
    {
        var directory = new DirectoryInfo(AppContext.BaseDirectory);
        while (directory is not null && !File.Exists(Path.Combine(directory.FullName, "scripts", "check-rules.sh")))
        {
            directory = directory.Parent;
        }

        return directory?.FullName ?? throw new InvalidOperationException("Repository root not found.");
    }
}
