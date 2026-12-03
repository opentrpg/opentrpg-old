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
    private static OptionPrerequisites PrerequisitesOf(JsonElement root, int depth)
    {
        if (root.ValueKind != JsonValueKind.Object)
        {
            return OptionPrerequisites.None;
        }

        var abilities = new Dictionary<string, int>(StringComparer.Ordinal);
        if (Property(root, "abilities") is { ValueKind: JsonValueKind.Object } scores)
        {
            foreach (var score in scores.EnumerateObject())
            {
                if (score.Value.ValueKind == JsonValueKind.Number && score.Value.TryGetInt32(out var minimum))
                {
                    abilities[score.Name.ToLowerInvariant()] = minimum;
                }
            }
        }

        var armor = new List<string>();
        var weapons = new List<string>();
        if (Property(root, "proficiency") is { ValueKind: JsonValueKind.Object } proficiency)
        {
            if (Property(proficiency, "armor") is { ValueKind: JsonValueKind.Array } armorList)
            {
                armor.AddRange(Strings(armorList).Select(ProficiencyKeys.NormalizeArmor).OfType<string>().Distinct(StringComparer.Ordinal));
            }

            if (Property(proficiency, "weapon") is { ValueKind: JsonValueKind.Array } weaponList)
            {
                weapons.AddRange(Strings(weaponList).Select(ProficiencyKeys.NormalizeWeapon).Distinct(StringComparer.Ordinal));
            }
        }

        return new OptionPrerequisites(Int(Property(root, "minLevel")), Text(Property(root, "pactBoon")), Text(Property(root, "cantrip")), abilities)
        {
            Races = Property(root, "races") is { ValueKind: JsonValueKind.Array } races
                ? Strings(races).Select(r => r.ToLowerInvariant()).Distinct(StringComparer.Ordinal).ToList()
                : [],
            ArmorProficiencies = armor,
            WeaponProficiencies = weapons,
            Spellcasting = Bool(Property(root, "spellcasting")),
            Subclasses = Property(root, "subclasses") is { ValueKind: JsonValueKind.Array } subclasses ? Strings(subclasses).Distinct(StringComparer.Ordinal).ToList() : [],
            Options = Property(root, "options") is { ValueKind: JsonValueKind.Array } picked ? Strings(picked).Distinct(StringComparer.Ordinal).ToList() : [],
            AnyOf = depth == 0 && Property(root, "anyOf") is { ValueKind: JsonValueKind.Array } alternatives
                ? alternatives.EnumerateArray().Select(a => PrerequisitesOf(a, depth + 1)).Where(a => !a.IsEmpty).ToList()
                : [],
            ClassFeature = Text(Property(root, "classFeature")) is { } feature && ClassFeatures.All.Contains(feature) ? feature : null,
            Classes = Property(root, "classes") is { ValueKind: JsonValueKind.Array } classes ? Strings(classes).Distinct(StringComparer.Ordinal).ToList() : [],
            CharacterLevel = Int(Property(root, "characterLevel")),
            SpellcastingAbilityMin = Int(Property(root, "spellcastingAbilityMin")),
            Sizes = Property(root, "sizes") is { ValueKind: JsonValueKind.Array } sizes
                ? Strings(sizes).Select(z => z.ToLowerInvariant()).Distinct(StringComparer.Ordinal).ToList()
                : [],
        };
    }
}
