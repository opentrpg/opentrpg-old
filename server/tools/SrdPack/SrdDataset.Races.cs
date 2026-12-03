using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static RaceDefinition MapRace(RaceJson r, IReadOnlyDictionary<string, TraitJson> traits) => new()
    {
        Index = r.Index,
        Name = r.Name ?? r.Index,
        Speed = r.Speed ?? 0,
        Size = r.Size ?? string.Empty,
        AbilityBonusesJson = AbilityBonusesJson(r.AbilityBonuses),
        TraitIndexes = Indexes(r.Traits),
        Languages = (r.Languages ?? []).Select(x => x.Name ?? x.Index ?? string.Empty).Where(n => n.Length > 0).ToList(),
        Age = r.Age ?? string.Empty,
        Alignment = r.Alignment ?? string.Empty,
        SizeDescription = r.SizeDescription ?? string.Empty,
        SubraceIndexes = Indexes(r.Subraces),
        ChoicesJson = OriginChoices(r.AbilityBonusOptions, r.LanguageOptions, r.StartingProficiencyOptions, Indexes(r.Traits), traits).ToJson(),
        Resistances = Resistances(Indexes(r.Traits)),
        GrantsJson = TraitGrants(Indexes(r.Traits), traits, ArmorStrengthIgnoredRaces.Contains(r.Index)),
    };

    private static SubraceDefinition MapSubrace(SubraceJson s, IReadOnlyDictionary<string, TraitJson> traits) => new()
    {
        Index = s.Index,
        RaceIndex = s.Race?.Index ?? string.Empty,
        Name = s.Name ?? s.Index,
        Description = string.Join("\n", s.Desc ?? []),
        AbilityBonusesJson = AbilityBonusesJson(s.AbilityBonuses),
        TraitIndexes = Indexes(s.RacialTraits),
        ChoicesJson = OriginChoices(s.AbilityBonusOptions, s.LanguageOptions, s.StartingProficiencyOptions, Indexes(s.RacialTraits), traits).ToJson(),
        Resistances = Resistances(Indexes(s.RacialTraits)),
        GrantsJson = TraitGrants(Indexes(s.RacialTraits), traits),
    };

    private static readonly Dictionary<string, string> TraitResistances = new(StringComparer.Ordinal)
    {
        ["dwarven-resilience"] = "poison",
        ["hellish-resistance"] = "fire",
    };

    private static readonly HashSet<string> ArmorStrengthIgnoredRaces = new(StringComparer.Ordinal) { "dwarf" };

    private static string? TraitGrants(IEnumerable<string> traitIndexes, IReadOnlyDictionary<string, TraitJson> traits, bool ignoreArmorStrength = false)
    {
        var skills = new List<string>();
        var tools = new List<string>();
        var weapons = new List<string>();
        foreach (var reference in traitIndexes.Select(traits.GetValueOrDefault).OfType<TraitJson>().SelectMany(t => t.Proficiencies ?? []))
        {
            var index = reference.Index;
            if (string.IsNullOrEmpty(index))
            {
                continue;
            }

            if (index.StartsWith("skill-", StringComparison.Ordinal))
            {
                skills.Add(index["skill-".Length..]);
            }
            else if (index.EndsWith("-tools", StringComparison.Ordinal) || index.EndsWith("-supplies", StringComparison.Ordinal) || index.EndsWith("-kit", StringComparison.Ordinal))
            {
                tools.Add(index);
            }
            else
            {
                weapons.Add(index);
            }
        }

        if (skills.Count + tools.Count + weapons.Count == 0 && !ignoreArmorStrength)
        {
            return null;
        }

        var grants = new Dictionary<string, object>
        {
            ["skills"] = skills.Distinct(StringComparer.Ordinal),
            ["weapons"] = weapons.Distinct(StringComparer.Ordinal),
            ["tools"] = tools.Distinct(StringComparer.Ordinal),
        };
        if (ignoreArmorStrength)
        {
            grants["ignoreArmorStrength"] = true;
        }

        return LevelChoiceJson.Serialize(grants);
    }

    private static List<string> Resistances(IEnumerable<string> traitIndexes) =>
        traitIndexes.Select(t => TraitResistances.GetValueOrDefault(t)).OfType<string>().Distinct(StringComparer.Ordinal).ToList();

    private static string AbilityBonusesJson(IEnumerable<AbilityBonusJson>? bonuses) =>
        JsonSerializer.Serialize(
            (bonuses ?? [])
                .Where(b => b.AbilityScore?.Index is not null)
                .Select(b => new AbilityBonus(b.AbilityScore!.Index!, b.Bonus ?? 0))
                .ToList(),
            CamelCase);
}
