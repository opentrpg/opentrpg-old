using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static RaceChoices OriginChoices(
        OptionSetJson? abilityOptions,
        OptionSetJson? languageOptions,
        OptionSetJson? proficiencyOptions,
        IEnumerable<string> traitIndexes,
        IReadOnlyDictionary<string, TraitJson> traits)
    {
        AbilityBonusChoice? abilities = null;
        if (abilityOptions is { Choose: > 0 } abilitySet)
        {
            var from = (abilitySet.From?.Options ?? [])
                .Where(o => o.AbilityScore?.Index is not null)
                .Select(o => (Option: new OriginOption(o.AbilityScore!.Index!, o.AbilityScore.Name ?? o.AbilityScore.Index!), Bonus: o.Bonus ?? 1))
                .ToList();
            abilities = new AbilityBonusChoice(abilitySet.Choose.Value, from.Count == 0 ? 1 : from[0].Bonus, from.Select(f => f.Option).ToList());
        }

        PickChoice? skills = null;
        PickChoice? tools = null;
        PickChoice? languages = Picks(languageOptions);
        CantripChoice? cantrip = null;
        var traitOptions = new List<TraitOptionChoice>();

        void AddProficiencyChoice(OptionSetJson? set)
        {
            if (set is not { Choose: > 0 })
            {
                return;
            }

            var options = References(set);
            if (options.Count > 0 && options.All(o => o.Index.StartsWith("skill-", StringComparison.Ordinal)))
            {
                skills = Merge(skills, new PickChoice(set.Choose.Value, options.Select(o => new OriginOption(o.Index["skill-".Length..], StripPrefix(o.Name, "Skill: "))).ToList()));
            }
            else
            {
                tools = Merge(tools, new PickChoice(set.Choose.Value, options));
            }
        }

        AddProficiencyChoice(proficiencyOptions);
        foreach (var traitIndex in traitIndexes)
        {
            if (!traits.TryGetValue(traitIndex, out var trait))
            {
                continue;
            }

            AddProficiencyChoice(trait.ProficiencyChoices);
            languages = Merge(languages, Picks(trait.LanguageOptions));
            if (trait.TraitSpecific is not { ValueKind: JsonValueKind.Object } specific)
            {
                continue;
            }

            if (specific.TryGetProperty("spell_options", out var spellOptions)
                && spellOptions.Deserialize<OptionSetJson>(JsonOptions) is { Choose: > 0 } spells)
            {
                var description = string.Join(" ", trait.Desc ?? []);
                var list = SpellcastingLevels.Keys.Concat(["warlock"]).FirstOrDefault(c => description.Contains($"{c} spell list", StringComparison.OrdinalIgnoreCase)) ?? "any";
                cantrip = new CantripChoice(spells.Choose.Value, list, References(spells));
            }

            if (specific.TryGetProperty("subtrait_options", out var subtraitOptions)
                && subtraitOptions.Deserialize<OptionSetJson>(JsonOptions) is { Choose: > 0 } subtraits)
            {
                var options = References(subtraits)
                    .Select(o => traits.GetValueOrDefault(o.Index) is { } subtrait ? TraitOptionOf(subtrait) : new TraitOption(o.Index, o.Name, []))
                    .ToList();
                traitOptions.Add(new TraitOptionChoice(trait.Index, trait.Name ?? trait.Index, subtraits.Choose.Value, options));
            }
        }

        return new RaceChoices
        {
            AbilityBonuses = abilities,
            Skills = skills,
            Languages = languages,
            Tools = tools,
            Cantrip = cantrip,
            TraitOptions = traitOptions,
        };
    }

    private static TraitOption TraitOptionOf(TraitJson subtrait)
    {
        string? damageType = null;
        string? damageName = null;
        BreathWeaponInfo? breath = null;
        var description = new List<string>();
        if (subtrait.TraitSpecific is { ValueKind: JsonValueKind.Object } specific)
        {
            if (specific.TryGetProperty("damage_type", out var type) && type.Deserialize<ReferenceJson>(JsonOptions) is { Index: not null } reference)
            {
                damageType = reference.Index;
                damageName = reference.Name ?? reference.Index;
                description.Add($"Damage resistance: {damageName}.");
            }

            if (specific.TryGetProperty("breath_weapon", out var breathJson) && breathJson.Deserialize<BreathWeaponJson>(JsonOptions) is { } weapon)
            {
                var area = weapon.AreaOfEffect is { Size: { } size, Type: { } shape } ? $"{size} ft. {shape}" : string.Empty;
                var damage = (weapon.Damage ?? [])
                    .SelectMany(d => d.DamageAtCharacterLevel ?? [])
                    .Select(d => (Ok: int.TryParse(d.Key, NumberStyles.Integer, CultureInfo.InvariantCulture, out var level), Level: level, Dice: d.Value))
                    .Where(d => d.Ok)
                    .GroupBy(d => d.Level)
                    .ToDictionary(g => g.Key, g => g.First().Dice);
                breath = new BreathWeaponInfo(weapon.Name ?? "Breath Weapon", area, weapon.Dc?.DcType?.Index ?? string.Empty, new SortedDictionary<int, string>(damage));
                description.Add($"{breath.Name}: {area}, {weapon.Dc?.DcType?.Name ?? string.Empty} saving throw, {breath.DiceAt(1)} {damageName} damage.");
            }
        }

        return new TraitOption(subtrait.Index, subtrait.Name ?? subtrait.Index, description)
        {
            DamageType = damageType,
            BreathWeapon = breath,
        };
    }

    private static List<OriginOption> References(OptionSetJson set) =>
        (set.From?.Options ?? [])
            .Where(o => o.Item?.Index is not null)
            .Select(o => new OriginOption(o.Item!.Index!, o.Item.Name ?? o.Item.Index!))
            .ToList();

    private static PickChoice? Picks(OptionSetJson? set) =>
        set is { Choose: > 0 }
            ? new PickChoice(set.Choose.Value, References(set).Select(o => new OriginOption(o.Name, o.Name)).ToList())
            : null;

    private static PickChoice? Merge(PickChoice? a, PickChoice? b) =>
        a is null ? b
        : b is null ? a
        : new PickChoice(a.Choose + b.Choose, a.From.Count == 0 || b.From.Count == 0 ? [] : [.. a.From, .. b.From.Where(o => a.From.All(x => x.Index != o.Index))]);

    private static string StripPrefix(string name, string prefix) =>
        name.StartsWith(prefix, StringComparison.Ordinal) ? name[prefix.Length..] : name;

    private static TraitDefinition MapTrait(TraitJson t) => new()
    {
        Index = t.Index,
        Name = t.Name ?? t.Index,
        Description = t.Desc ?? [],
        RaceIndexes = Indexes(t.Races),
        SubraceIndexes = Indexes(t.Subraces),
    };
}
