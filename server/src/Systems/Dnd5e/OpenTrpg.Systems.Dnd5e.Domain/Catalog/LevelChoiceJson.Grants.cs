using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static partial class LevelChoiceJson
{
    public static OptionGrants ParseGrants(string? json) =>
        Parse(json, root =>
        {
            if (root.ValueKind != JsonValueKind.Object)
            {
                return OptionGrants.None;
            }

            IReadOnlyList<string> List(string name) =>
                Property(root, name) is { ValueKind: JsonValueKind.Array } list ? Strings(list) : [];

            var spells = new List<GrantedSpell>();
            if (Property(root, "spells") is { ValueKind: JsonValueKind.Array } spellList)
            {
                foreach (var entry in spellList.EnumerateArray())
                {
                    if (entry.ValueKind == JsonValueKind.String && entry.GetString() is { Length: > 0 } plain)
                    {
                        spells.Add(new GrantedSpell(plain, null));
                    }
                    else if (entry.ValueKind == JsonValueKind.Object && Text(Property(entry, "index")) is { } index)
                    {
                        spells.Add(new GrantedSpell(index, Int(Property(entry, "minLevel"))) { Uses = Uses(Property(entry, "uses")) });
                    }
                }
            }

            return new OptionGrants(
                List("skills"),
                List("cantrips"),
                spells,
                List("armor"),
                List("weapons"),
                List("tools"),
                List("languages"),
                List("savingThrows"))
            {
                SpellcastingAbility = Text(Property(root, "spellcastingAbility")) is { } ability && Abilities.IsValid(ability) ? ability : null,
                Options = List("options"),
                Resistances = List("resistances"),
                Immunities = List("immunities"),
                ConditionImmunities = List("conditionImmunities"),
                Size = Text(Property(root, "size"))?.ToLowerInvariant(),
                RemoveSavingThrows = Property(root, "removeSavingThrows") is { ValueKind: JsonValueKind.Object } remove && Int(Property(remove, "choose")) is { } choose and > 0
                    ? new RemovedSavingThrows(
                        choose,
                        Property(remove, "from") is { ValueKind: JsonValueKind.Array } removeFrom
                            ? Strings(removeFrom).Select(a => a.ToLowerInvariant()).Where(Abilities.IsValid).Distinct(StringComparer.Ordinal).ToList()
                            : [])
                    : null,
                SkillChoicesDelta = Int(Property(root, "skillChoicesDelta")) ?? 0,
                RemoveSkills = List("removeSkills"),
                NaturalWeapons = Property(root, "naturalWeapons") is { ValueKind: JsonValueKind.Array } weapons
                    ? weapons.EnumerateArray().Select(NaturalWeaponOf).OfType<NaturalWeapon>().ToList()
                    : [],
            };
        }) ?? OptionGrants.None;

    private static NaturalWeapon? NaturalWeaponOf(JsonElement entry)
    {
        if (entry.ValueKind != JsonValueKind.Object || Text(Property(entry, "name")) is not { } name)
        {
            return null;
        }

        var byLevel = new Dictionary<int, string>();
        if (Property(entry, "damageByCharacterLevel") is { ValueKind: JsonValueKind.Object } table)
        {
            foreach (var level in table.EnumerateObject())
            {
                if (int.TryParse(level.Name, NumberStyles.None, CultureInfo.InvariantCulture, out var number) && number is >= 1 and <= 20 && Text(level.Value) is { } dice)
                {
                    byLevel[number] = dice;
                }
            }
        }

        return new NaturalWeapon(name, Text(Property(entry, "damage")), Text(Property(entry, "damageType"))?.ToLowerInvariant() ?? string.Empty)
        {
            DamageByCharacterLevel = byLevel,
            Finesse = Bool(Property(entry, "finesse")),
            Reach = Int(Property(entry, "reach")) ?? 5,
            Uses = Uses(Property(entry, "uses")),
        };
    }
}
