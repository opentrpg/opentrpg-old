using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class ClassResourceRules
{
    public const int Unlimited = 999;

    public const string Rage = "rage";
    public const string BardicInspiration = "bardic-inspiration";
    public const string ChannelDivinity = "channel-divinity";
    public const string WildShape = "wild-shape";
    public const string SecondWind = "second-wind";
    public const string ActionSurge = "action-surge";
    public const string Indomitable = "indomitable";
    public const string Ki = "ki";
    public const string LayOnHands = "lay-on-hands";
    public const string SorceryPoints = "sorcery-points";
    public const string ArcaneRecovery = "arcane-recovery";
    public const string NaturalRecovery = "natural-recovery";

    public const int NaturalRecoveryMinLevel = 2;

    public static bool IsCircleOfTheLand(string? subclassIndex) =>
        subclassIndex is not null
        && (subclassIndex == "land" || subclassIndex.StartsWith("circle-of-the-land", StringComparison.Ordinal));

    public static string BardicInspirationDie(int level) => level >= 15 ? "d12" : level >= 10 ? "d10" : level >= 5 ? "d8" : "d6";

    private static readonly int[] RageCount = [2, 2, 3, 3, 3, 4, 4, 4, 4, 4, 4, 5, 5, 5, 5, 5, 6, 6, 6, Unlimited];

    public static IReadOnlyList<ResourceTemplate> For(string classIndex, int level, IReadOnlyDictionary<string, int> abilityModifiers)
    {
        ArgumentNullException.ThrowIfNull(abilityModifiers);
        if (level is < AbilityRules.MinLevel or > AbilityRules.MaxLevel)
        {
            throw new ArgumentOutOfRangeException(nameof(level), level, $"Class level must be between {AbilityRules.MinLevel} and {AbilityRules.MaxLevel}.");
        }

        var result = new List<ResourceTemplate>();
        void Add(string key, string name, int max, ResourceRecharge recharge) => result.Add(new ResourceTemplate(key, name, max, recharge)
        {
            SourceKind = ResourceSourceKinds.Feature,
            SourceIndex = FeatureIndex(classIndex, key),
        });

        switch (classIndex)
        {
            case "barbarian":
                Add(Rage, "Rage", RageCount[level - 1], ResourceRecharge.LongRest);
                break;
            case "bard":
                result.Add(new ResourceTemplate(
                    BardicInspiration,
                    "Bardic Inspiration",
                    Math.Max(1, abilityModifiers.GetValueOrDefault(Abilities.Cha)),
                    level >= 5 ? ResourceRecharge.ShortRest : ResourceRecharge.LongRest)
                {
                    Dice = BardicInspirationDie(level),
                    SourceKind = ResourceSourceKinds.Feature,
                    SourceIndex = FeatureIndex(classIndex, BardicInspiration),
                });
                break;
            case "cleric" when level >= 2:
                Add(ChannelDivinity, "Channel Divinity", level >= 18 ? 3 : level >= 6 ? 2 : 1, ResourceRecharge.ShortRest);
                break;
            case "druid" when level >= 2:
                Add(WildShape, "Wild Shape", level >= 20 ? Unlimited : 2, ResourceRecharge.ShortRest);
                break;
            case "fighter":
                Add(SecondWind, "Second Wind", 1, ResourceRecharge.ShortRest);
                if (level >= 2)
                {
                    Add(ActionSurge, "Action Surge", level >= 17 ? 2 : 1, ResourceRecharge.ShortRest);
                }

                if (level >= 9)
                {
                    Add(Indomitable, "Indomitable", level >= 17 ? 3 : level >= 13 ? 2 : 1, ResourceRecharge.LongRest);
                }

                break;
            case "monk" when level >= 2:
                Add(Ki, "Ki", level, ResourceRecharge.ShortRest);
                break;
            case "paladin":
                Add(LayOnHands, "Lay on Hands", 5 * level, ResourceRecharge.LongRest);
                if (level >= 3)
                {
                    Add(ChannelDivinity, "Channel Divinity", 1, ResourceRecharge.ShortRest);
                }

                break;
            case "sorcerer" when level >= 2:
                Add(SorceryPoints, "Sorcery Points", level, ResourceRecharge.LongRest);
                break;
            case "wizard":
                Add(ArcaneRecovery, "Arcane Recovery", 1, ResourceRecharge.LongRest);
                break;
        }

        return result;
    }

    public static IReadOnlyList<ResourceTemplate> ForClasses(IEnumerable<CharacterClassLevel> classes, IReadOnlyDictionary<string, int> abilityModifiers)
    {
        ArgumentNullException.ThrowIfNull(classes);

        return classes
            .OrderBy(c => c.Order)
            .SelectMany(c => For(c.ClassIndex, c.Level, abilityModifiers).Concat(ForSubclass(c)))
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .Select(g => g.MaxBy(t => t.Max)!)
            .ToList();
    }

    public static IReadOnlyList<string> ClassesWithResources { get; } =
        ["barbarian", "bard", "cleric", "druid", "fighter", "monk", "paladin", "sorcerer", "wizard"];

    public static IReadOnlyDictionary<string, string> KeysFor(string classIndex)
    {
        var result = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var template in For(classIndex, AbilityRules.MaxLevel, new Dictionary<string, int>()))
        {
            result[template.Key] = template.Name;
        }

        if (classIndex == "druid")
        {
            result[NaturalRecovery] = "Natural Recovery";
        }

        return result;
    }

    public static string? NameOf(string key) =>
        ClassesWithResources.Select(c => KeysFor(c).GetValueOrDefault(key)).FirstOrDefault(n => n is not null);

    public static IReadOnlyList<ResourceTemplate> ForSubclass(CharacterClassLevel entry)
    {
        ArgumentNullException.ThrowIfNull(entry);
        return entry.ClassIndex == "druid" && entry.Level >= NaturalRecoveryMinLevel && IsCircleOfTheLand(entry.SubclassIndex)
            ? [new ResourceTemplate(NaturalRecovery, "Natural Recovery", 1, ResourceRecharge.LongRest)
            {
                SourceKind = ResourceSourceKinds.Feature,
                SourceIndex = FeatureIndex("druid", NaturalRecovery),
            }]
            : [];
    }

    public static string? FeatureIndex(string classIndex, string key) => (classIndex, key) switch
    {
        ("barbarian", Rage) => "rage",
        ("bard", BardicInspiration) => "bardic-inspiration-d6",
        ("cleric", ChannelDivinity) => "channel-divinity-1-rest",
        ("paladin", ChannelDivinity) => "channel-divinity",
        ("druid", WildShape) => "wild-shape-cr-1-4-or-below-no-flying-or-swim-speed",
        ("druid", NaturalRecovery) => "natural-recovery",
        ("fighter", SecondWind) => "second-wind",
        ("fighter", ActionSurge) => "action-surge-1-use",
        ("fighter", Indomitable) => "indomitable-1-use",
        ("monk", Ki) => "ki",
        ("paladin", LayOnHands) => "lay-on-hands",
        ("sorcerer", SorceryPoints) => "font-of-magic",
        ("wizard", ArcaneRecovery) => "arcane-recovery",
        _ => null,
    };
}
