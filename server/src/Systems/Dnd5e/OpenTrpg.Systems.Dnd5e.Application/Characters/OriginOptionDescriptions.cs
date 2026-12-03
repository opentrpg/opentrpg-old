using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class OriginOptionDescriptions
{
    public sealed record LanguageInfo(string Name, bool Exotic, string Speakers, string? Script, string? Description);

    public static IReadOnlyList<LanguageInfo> Languages =>
    [
        new("Common", false, Strings.CharLangSpeakersHumans, Strings.CharLangScriptCommon, null),
        new("Dwarvish", false, Strings.CharLangSpeakersDwarves, Strings.CharLangScriptDwarvish, "Dwarvish is full of hard consonants and guttural sounds."),
        new("Elvish", false, Strings.CharLangSpeakersElves, Strings.CharLangScriptElvish, "Elvish is fluid, with subtle intonations and intricate grammar. Elven literature is rich and varied, and their songs and poems are famous among other races. Many bards learn their language so they can add Elvish ballads to their repertoires."),
        new("Giant", false, Strings.CharLangSpeakersOgresGiants, Strings.CharLangScriptDwarvish, null),
        new("Gnomish", false, Strings.CharLangSpeakersGnomes, Strings.CharLangScriptDwarvish, "The Gnomish language, which uses the Dwarvish script, is renowned for its technical treatises and its catalogs of knowledge about the natural world."),
        new("Goblin", false, Strings.CharLangSpeakersGoblinoids, Strings.CharLangScriptDwarvish, null),
        new("Halfling", false, Strings.CharLangSpeakersHalflings, Strings.CharLangScriptCommon, "The Halfling language isn't secret, but halflings are loath to share it with others. They write very little, so they don't have a rich body of literature. Their oral tradition, however, is very strong."),
        new("Orc", false, Strings.CharLangSpeakersOrcs, Strings.CharLangScriptDwarvish, "Orc is a harsh, grating language with hard consonants. It has no script of its own but is written in the Dwarvish script."),
        new("Abyssal", true, Strings.CharLangSpeakersDemons, Strings.CharLangScriptInfernal, null),
        new("Celestial", true, Strings.CharLangSpeakersCelestials, Strings.CharLangScriptCelestial, null),
        new("Draconic", true, Strings.CharLangSpeakersDragons, Strings.CharLangScriptDraconic, "Draconic is thought to be one of the oldest languages and is often used in the study of magic. The language sounds harsh to most other creatures and includes numerous hard consonants and sibilants."),
        new("Deep Speech", true, Strings.CharLangSpeakersAboleths, null, null),
        new("Infernal", true, Strings.CharLangSpeakersDevils, Strings.CharLangScriptInfernal, null),
        new("Primordial", true, Strings.CharLangSpeakersElementals, Strings.CharLangScriptDwarvish, null),
        new("Sylvan", true, Strings.CharLangSpeakersFey, Strings.CharLangScriptElvish, null),
        new("Undercommon", true, Strings.CharLangSpeakersUnderdark, Strings.CharLangScriptElvish, null),
    ];

    private static Dictionary<string, LanguageInfo> LanguagesByKey() => Languages
        .SelectMany(l => new[] { (Key: l.Name, Info: l), (Key: l.Name.Replace(' ', '-'), Info: l) })
        .DistinctBy(p => p.Key, StringComparer.OrdinalIgnoreCase)
        .ToDictionary(p => p.Key, p => p.Info, StringComparer.OrdinalIgnoreCase);

    public static IReadOnlyList<string> Language(string nameOrIndex)
    {
        if (!LanguagesByKey().TryGetValue(nameOrIndex, out var info))
        {
            return [Strings.CharLangDefault];
        }

        var summary = string.Format(Strings.CharLangSummary, info.Exotic ? Strings.CharWordExotic : Strings.CharWordStandard, info.Speakers)
            + (info.Script is null ? Strings.CharLangNoScript : string.Format(Strings.CharLangScriptLine, info.Script));
        return info.Description is null ? [summary] : [summary, info.Description];
    }

    private static Dictionary<string, string> AbilityTexts() => new(StringComparer.Ordinal)
    {
        ["str"] = Strings.CharAbilityTextStr,
        ["dex"] = Strings.CharAbilityTextDex,
        ["con"] = Strings.CharAbilityTextCon,
        ["int"] = Strings.CharAbilityTextInt,
        ["wis"] = Strings.CharAbilityTextWis,
        ["cha"] = Strings.CharAbilityTextCha,
    };

    public static IReadOnlyList<string> Ability(string ability) =>
        [AbilityTexts().GetValueOrDefault(ability, Strings.CharAbilityDefault)];

    public static IReadOnlyList<string> Tool(ItemTemplate? item) =>
        item?.Description.Where(d => !string.IsNullOrWhiteSpace(d)).ToList() ?? [];

    public static string ToolChoiceNote(int choose) =>
        string.Format(Strings.CharToolChoiceNote, choose == 1 ? Strings.CharWordOneFeminine : choose.ToString(System.Globalization.CultureInfo.InvariantCulture));

    public static IReadOnlyList<string> Weapon(ItemTemplate item)
    {
        var rules = item.Dnd5e;
        var summary = new List<string> { WeaponCategory(item.Subcategory) };
        if (!string.IsNullOrWhiteSpace(rules.DamageDice))
        {
            var type = string.IsNullOrWhiteSpace(rules.DamageType) ? null : DamageTypes.Spanish(rules.DamageType.Trim().ToLowerInvariant()).ToLowerInvariant();
            summary.Add(type is null ? rules.DamageDice : $"{rules.DamageDice} {type}");
        }

        if (!string.IsNullOrWhiteSpace(rules.VersatileDice))
        {
            summary.Add(string.Format(Strings.CharWeaponVersatile, rules.VersatileDice));
        }

        if (rules.RangeNormal is { } normal)
        {
            summary.Add(rules.RangeLong is { } far ? string.Format(Strings.CharWeaponRangeNormalLong, normal, far) : string.Format(Strings.CharWeaponRangeNormal, normal));
        }

        var lines = new List<string> { string.Join(" · ", summary) };
        var properties = rules.Properties.Where(p => !string.IsNullOrWhiteSpace(p)).ToList();
        if (properties.Count > 0)
        {
            lines.Add(string.Format(Strings.CharWeaponProperties, string.Join(", ", properties)));
        }

        lines.AddRange(item.Description.Where(d => !string.IsNullOrWhiteSpace(d)));
        return lines;
    }

    private static string WeaponCategory(string? subcategory)
    {
        var parts = new List<string>();
        foreach (var word in (subcategory ?? string.Empty).Split(' ', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            var localized = word.ToLowerInvariant() switch
            {
                "simple" => Strings.CharWeaponAdjSimple,
                "martial" => Strings.CharWeaponAdjMartial,
                "exotic" => Strings.CharWeaponAdjExotic,
                "melee" => Strings.CharWeaponAdjMelee,
                "ranged" => Strings.CharWeaponAdjRanged,
                _ => null,
            };
            if (localized is not null)
            {
                parts.Add(localized);
            }
        }

        return parts.Count == 0 ? Strings.CharWeaponWord : string.Format(Strings.CharWeaponKind, string.Join(' ', parts));
    }

    public static IReadOnlyList<string> Skill(SkillDefinition? skill, string name) =>
        skill is { Description.Count: > 0 }
            ? skill.Description
            : [skill is null ? string.Format(Strings.CharSkillNamed, name) : string.Format(Strings.CharSkillBasedOn, BreakdownLabels.Ability(skill.AbilityIndex))];
}
