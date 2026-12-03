using OpenTrpg.Core.Application.Requirements;
using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record ClassSpellcastingDto(string Progression, string Preparation, bool Ritual, string? Focus)
{
    public IReadOnlyDictionary<int, int>? MaxSpellLevel { get; init; }

    public IReadOnlyList<int>? HitPointCost { get; init; }

    public string? UsesResource { get; init; }

    public IReadOnlyList<string> TreatAsRitual { get; init; } = [];

    public static ClassSpellcastingDto From(ClassSpellcastingInfo info) => new(info.Progression, info.Preparation, info.Ritual, info.Focus)
    {
        MaxSpellLevel = info.MaxSpellLevels,
        HitPointCost = info.HitPointCost,
        UsesResource = info.UsesResource,
        TreatAsRitual = info.TreatAsRitual ?? [],
    };
}

public sealed record ClassMulticlassingDto(
    IReadOnlyDictionary<string, int> Prerequisites,
    IReadOnlyList<string> Armor,
    IReadOnlyList<string> Weapons,
    IReadOnlyList<string> Tools,
    int Skills)
{
    public IReadOnlyList<IReadOnlyDictionary<string, int>> AnyOf { get; init; } = [];

    public IReadOnlyDictionary<int, MulticlassLevelProficiencies> ProficienciesByLevel { get; init; } = new Dictionary<int, MulticlassLevelProficiencies>();

    public string? PrerequisitesText { get; init; }

    public static ClassMulticlassingDto From(ClassMulticlassing m) => new(m.Prerequisites, m.Armor, m.Weapons, m.Tools, m.Skills)
    {
        AnyOf = m.AnyOf,
        ProficienciesByLevel = m.ProficienciesByLevel,
        PrerequisitesText = MulticlassRules.Missing(m, _ => 0),
    };
}

public sealed record ClassResourceDto(string Key, string Name, string Max, IReadOnlyDictionary<int, int>? MaxByLevel, string Recharge)
{
    public string? RechargeText { get; init; }

    public string Timing { get; init; } = nameof(ResourceTiming.Any);

    public IReadOnlyList<string> Allows { get; init; } = [];

    public string? MaxScale { get; init; }

    public string? OriginalName { get; init; }

    public static ClassResourceDto From(OptionResource r, ContentTexts texts) => From(r, texts.For(r.TextSource, r.Localized));

    private static ClassResourceDto From(OptionResource r, TextResolution t) => new(r.Key, t.Text("name", r.Name), r.Max, r.MaxByLevel?.Entries, r.Recharge.ToString())
    {
        OriginalName = t.Named("name", r.Name).OriginalName,
        MaxScale = r.MaxByLevel?.Scale,
        RechargeText = t.NullableText("rechargeText", r.RechargeText),
        Timing = r.Timing.ToString(),
        Allows = r.Allows.Select(a => a.ToString()).ToList(),
    };
}
