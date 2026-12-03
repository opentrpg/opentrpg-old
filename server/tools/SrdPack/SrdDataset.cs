using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Tools.SrdPack;

internal sealed record SrdCatalog(
    IReadOnlyList<ClassDefinition> Classes,
    IReadOnlyList<ClassLevel> ClassLevels,
    IReadOnlyList<SubclassDefinition> Subclasses,
    IReadOnlyList<SubclassLevel> SubclassLevels,
    IReadOnlyList<FeatureDefinition> Features,
    IReadOnlyList<RaceDefinition> Races,
    IReadOnlyList<SubraceDefinition> Subraces,
    IReadOnlyList<TraitDefinition> Traits,
    IReadOnlyList<SpellDefinition> Spells,
    IReadOnlyList<(string Index, Dnd5eItemData Data)> Items,
    IReadOnlyList<ConditionDefinition> Conditions,
    IReadOnlyList<SkillDefinition> Skills,
    IReadOnlyList<BackgroundDefinition> Backgrounds,
    IReadOnlyList<EquipmentCategory> EquipmentCategories)
{
    public IReadOnlyList<ReferenceEntry> ReferenceEntries { get; init; } = [];
}

internal static partial class SrdDataset
{
    public static string Directory { get; set; } = string.Empty;

    private const string ResourcePrefix = "5e-SRD-";

    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.SnakeCaseLower,
        PropertyNameCaseInsensitive = true,
        NumberHandling = JsonNumberHandling.AllowReadingFromString,
        Converters = { new StringListConverter() },
    };

    private static readonly JsonSerializerOptions CamelCase = new(JsonSerializerDefaults.Web);

    private static readonly Dictionary<string, int> SpellcastingLevels = new(StringComparer.Ordinal)
    {
        ["bard"] = 1,
        ["cleric"] = 1,
        ["druid"] = 1,
        ["sorcerer"] = 1,
        ["wizard"] = 1,
        ["warlock"] = 1,
        ["paladin"] = 2,
        ["ranger"] = 2,
    };

    private static readonly HashSet<string> PactCasters = new(StringComparer.Ordinal) { "warlock" };

    private static readonly Dictionary<string, StartingGold> StartingWealth = new(StringComparer.Ordinal)
    {
        ["barbarian"] = new("2d4", 10),
        ["bard"] = new("5d4", 10),
        ["cleric"] = new("5d4", 10),
        ["druid"] = new("2d4", 10),
        ["fighter"] = new("5d4", 10),
        ["monk"] = new("5d4", 1),
        ["paladin"] = new("5d4", 10),
        ["ranger"] = new("5d4", 10),
        ["rogue"] = new("4d4", 10),
        ["sorcerer"] = new("3d4", 10),
        ["warlock"] = new("4d4", 10),
        ["wizard"] = new("4d4", 10),
    };

    private static readonly Lazy<IReadOnlyDictionary<string, IReadOnlyList<StartingItem>>> PackContentsCache =
        new(() => PackContentsOf(Read<EquipmentJson>("Equipment")));

    public static IReadOnlyDictionary<string, IReadOnlyList<StartingItem>> PackContents => PackContentsCache.Value;

    public static SrdCatalog Load()
    {
        var subclassFiles = Read<SubclassJson>("Subclasses");
        var levelFiles = Read<LevelJson>("Levels");
        var equipment = Read<EquipmentJson>("Equipment");
        var contents = PackContentsOf(equipment);
        var traits = Read<TraitJson>("Traits");
        var traitsByIndex = traits.ToDictionary(t => t.Index, StringComparer.Ordinal);

        return new SrdCatalog(
            Read<ClassJson>("Classes").Select(c => MapClass(c, subclassFiles, contents)).ToList(),
            levelFiles.Where(l => l.Subclass is null).Select(MapClassLevel).ToList(),
            subclassFiles.Select(MapSubclass).ToList(),
            levelFiles.Where(l => l.Subclass is not null).Select(MapSubclassLevel).ToList(),
            Read<FeatureJson>("Features").Select(MapFeature).ToList(),
            Read<RaceJson>("Races").Select(r => MapRace(r, traitsByIndex)).ToList(),
            Read<SubraceJson>("Subraces").Select(s => MapSubrace(s, traitsByIndex)).ToList(),
            traits.Select(MapTrait).ToList(),
            Read<SpellJson>("Spells").Select(MapSpell).ToList(),
            [
                .. equipment.Select(e => (e.Index, MapEquipment(e))),
                .. Read<MagicItemJson>("Magic-Items").Select(m => (m.Index, MapMagicItem(m))),
            ],
            [.. Read<ConditionJson>("Conditions").Select(MapCondition), Concentration],
            Read<SkillJson>("Skills").Select(MapSkill).ToList(),
            Read<BackgroundJson>("Backgrounds").Select(b => MapBackground(b, contents)).ToList(),
            Read<EquipmentCategoryJson>("Equipment-Categories").Select(MapEquipmentCategory).ToList())
        {
            ReferenceEntries = LoadReferenceEntries(),
        };
    }

    private static List<ReferenceEntry> LoadReferenceEntries()
    {
        static ReferenceEntry Entry(string kind, string index, string? name, IEnumerable<string>? description) => new()
        {
            Kind = kind,
            Index = index,
            Name = name ?? index,
            DescriptionJson = JsonSerializer.Serialize((description ?? []).Where(d => !string.IsNullOrWhiteSpace(d)).ToList()),
            Source = Dnd5eCatalogSources.Srd,
        };

        var categories = Read<EquipmentCategoryJson>("Equipment-Categories");
        var toolDescriptions = Read<EquipmentJson>("Equipment")
            .Where(e => e.Desc is { Count: > 0 })
            .ToDictionary(e => e.Index, e => (IEnumerable<string>?)e.Desc, StringComparer.Ordinal);
        return
        [
            .. Read<LanguageJson>("Languages").Select(l => Entry(
                ReferenceEntry.Languages,
                l.Index,
                l.Name,
                [string.Join("; ", new[] { l.Type, l.Script is null ? null : $"Script: {l.Script}", l.TypicalSpeakers is { Count: > 0 } speakers ? $"Typical speakers: {string.Join(", ", speakers)}" : null }.OfType<string>())])),
            .. Read<DescribedJson>("Weapon-Properties").Select(p => Entry(ReferenceEntry.WeaponProperties, p.Index, p.Name, p.Desc)),
            .. categories.Select(c => Entry(ReferenceEntry.EquipmentCategories, c.Index, c.Name, null)),
            .. Read<DescribedJson>("Damage-Types").Select(d => Entry(ReferenceEntry.DamageTypes, d.Index, d.Name, d.Desc)),
            .. Read<DescribedJson>("Magic-Schools").Select(m => Entry(ReferenceEntry.MagicSchools, m.Index, m.Name, m.Desc)),
            .. categories.Where(c => c.Index == "tools").SelectMany(c => c.Equipment ?? [])
                .Where(t => t.Index is not null)
                .DistinctBy(t => t.Index)
                .Select(t => Entry(ReferenceEntry.Tools, t.Index!, t.Name, toolDescriptions.GetValueOrDefault(t.Index!))),
        ];
    }

    public static int? ToCopper(int? quantity, string? unit)
    {
        if (quantity is null)
        {
            return null;
        }

        int? factor = unit?.Trim().ToLowerInvariant() switch
        {
            "cp" => 1,
            "sp" => 10,
            "ep" => 50,
            "gp" => 100,
            "pp" => 1000,
            _ => null,
        };
        return factor is null ? null : quantity.Value * factor.Value;
    }

    private static List<T> Read<T>(string name)
    {
        var path = Path.Combine(Directory, $"{ResourcePrefix}{name}.json");
        using var stream = File.OpenRead(path);
        return JsonSerializer.Deserialize<List<T>>(stream, JsonOptions) ?? [];
    }

}
