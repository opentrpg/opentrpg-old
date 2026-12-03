using System.Text.Json;
using System.Text.RegularExpressions;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const int CurrentFormatVersion = 3;

    public const int LevelChoicesFormatVersion = 2;

    public const int MaxListEntries = 1000;

    public const int MaxParagraphs = 200;

    public const int ParagraphMaxLength = 10_000;

    public const int NameMaxLength = 200;

    public const int IndexMaxLength = 100;

    public const int VersionMaxLength = 40;

    public const int ShortTextMaxLength = 100;

    public const int LongTextMaxLength = 10_000;

    public static readonly IReadOnlyList<string> Schools =
        ["abjuration", "conjuration", "divination", "enchantment", "evocation", "illusion", "necromancy", "transmutation"];

    public static readonly IReadOnlyList<string> Sizes = ["Tiny", "Small", "Medium", "Large", "Huge", "Gargantuan"];

    private static readonly JsonSerializerOptions CamelCase = new(JsonSerializerDefaults.Web);

    private readonly ContentPackContext _context;

    private readonly List<string> _errors = [];

    private readonly Dictionary<string, HashSet<string>> _seen = new(StringComparer.Ordinal);

    private string _id = string.Empty;

    private int _formatVersion = CurrentFormatVersion;

    private readonly Dictionary<string, string> _classes;

    private readonly HashSet<string> _casterClasses;

    private readonly HashSet<string> _cantripOnlyClasses;

    private readonly HashSet<string> _packClasses = new(StringComparer.Ordinal);

    private readonly Dictionary<string, string> _skills;

    private readonly HashSet<string> _equipmentCategories;

    private readonly Dictionary<string, IReadOnlyList<StartingItem>> _itemContents;

    public ContentPackValidator(ContentPackContext context)
    {
        _context = context;
        _classes = new Dictionary<string, string>(context.Classes, StringComparer.Ordinal);
        _casterClasses = new HashSet<string>(context.CasterClasses ?? new HashSet<string>(), StringComparer.Ordinal);
        _cantripOnlyClasses = new HashSet<string>(context.CantripOnlyClasses ?? new HashSet<string>(), StringComparer.Ordinal);
        _skills = new Dictionary<string, string>(context.Skills, StringComparer.Ordinal);
        _equipmentCategories = new HashSet<string>(context.EquipmentCategories ?? new HashSet<string>(), StringComparer.Ordinal);
        _itemContents = new Dictionary<string, IReadOnlyList<StartingItem>>(
            context.ItemContents ?? new Dictionary<string, IReadOnlyList<StartingItem>>(), StringComparer.Ordinal);
    }

    private bool IsBasePack => _context.BaseId is not null;

    public IReadOnlyList<string> Requires { get; private set; } = [];

    public IReadOnlyList<string> Errors => _errors;

    public Dictionary<string, Dictionary<string, string>> IndexPaths { get; } = new(StringComparer.Ordinal);

    public string Id => _id;

    public string Name { get; private set; } = string.Empty;

    public string Version { get; private set; } = string.Empty;

    [GeneratedRegex("^[a-z0-9-]{3,40}$")]
    private static partial Regex PackIdPattern();

    [GeneratedRegex("^[a-z0-9-]+$")]
    private static partial Regex IndexPattern();

    public void AddError(string path, string message) => _errors.Add($"{path}: {message}");
}
