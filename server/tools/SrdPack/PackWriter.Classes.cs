using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private JsonObject Class(ClassDefinition c)
    {
        if (c.SpellcastingJson is not null || c.ResourcesJson is not null || c.SpellListJson is not null
            || c.SubclassLevel != 0 || c.Description.Count > 0)
        {
            throw new InvalidOperationException($"Class '{c.Index}': the SRD classes have no pack-only fields.");
        }

        var armor = new List<string>();
        var weapons = new List<string>();
        var tools = new List<string>();
        foreach (var name in c.ProficiencyNames)
        {
            (name.Contains("armor", StringComparison.OrdinalIgnoreCase) || name == "Shields" ? armor
                : name.Contains("Kit", StringComparison.Ordinal) || name.Contains("Tools", StringComparison.Ordinal) || name.Contains("Supplies", StringComparison.Ordinal) ? tools
                : weapons).Add(name);
        }

        if (!armor.Concat(weapons).Concat(tools).SequenceEqual(c.ProficiencyNames))
        {
            throw new InvalidOperationException($"Class '{c.Index}': the proficiencies are not in the order armor, weapons, tools.");
        }

        var json = Obj(("index", c.Index), ("name", c.Name), ("hitDie", c.HitDie), ("savingThrows", Strings(c.SavingThrows)));
        var proficiencies = new JsonObject();
        Put(proficiencies, "armor", Strings(armor));
        Put(proficiencies, "weapons", Strings(weapons));
        Put(proficiencies, "tools", Strings(tools));
        Put(json, "proficiencies", proficiencies);
        var skillChoices = JsonNode.Parse(c.SkillChoicesJson)!.AsObject();
        if (skillChoices["choose"]!.GetValue<int>() > 0)
        {
            json["skillChoices"] = skillChoices;
        }

        Put(json, "startingEquipment", c.StartingEquipment is { } equipment ? StartingEquipment(equipment) : null);
        Put(json, "startingEquipmentText", c.StartingEquipmentText);
        json["multiclassing"] = Multiclassing(c.Multiclassing!);
        Put(json, "panel", SrdClassPanels.For(c.Index));
        Put(json, "color", SrdClassColors.For(c.Index));
        Put(json, "subclassFlavor", c.SubclassFlavor);
        if (c.SpellcastingAbility is not null)
        {
            json["spellcastingAbility"] = c.SpellcastingAbility;
            json["multiclassSpellcasting"] = c.IsPactCaster ? "pact" : c.SpellcastingLevel switch
            {
                0 => "none",
                1 => "full",
                2 => "half",
                3 => "third",
                _ => throw new InvalidOperationException($"Class '{c.Index}': unknown spellcasting level {c.SpellcastingLevel}."),
            };
            json["spellPreparation"] = SrdSpellcasting.Preparation(c.Index);
            Put(json, "spellbook", SrdSpellcasting.Spellbook(c.Index));
        }
        else if (c.IsSpellcaster || c.SpellcastingLevel != 0 || c.IsPactCaster)
        {
            throw new InvalidOperationException($"Class '{c.Index}': a caster without spellcasting ability.");
        }

        var levels = catalog.ClassLevels.Where(l => l.ClassIndex == c.Index).OrderBy(l => l.Level).ToList();
        if (levels.Select(l => l.Level).SequenceEqual(Enumerable.Range(1, 20)) is false)
        {
            throw new InvalidOperationException($"Class '{c.Index}': the levels are not 1 to 20.");
        }

        var listed = new HashSet<string>(StringComparer.Ordinal);
        var asiSoFar = 0;
        var levelArray = new JsonArray();
        foreach (var level in levels)
        {
            if (level.Index != $"{c.Index}-{level.Level}")
            {
                throw new InvalidOperationException($"Class level '{level.Index}' does not follow the pattern <class>-<level>.");
            }

            var entry = Obj(("level", level.Level), ("profBonus", level.ProfBonus));

            var asi = AsiLevels(c.Index).Contains(level.Level);
            asiSoFar += asi ? 1 : 0;
            if (level.AbilityScoreBonuses != asiSoFar)
            {
                Console.Error.WriteLine($"warning: class level '{level.Index}': the dataset counts {level.AbilityScoreBonuses} ability score improvements; the pack, {asiSoFar}.");
            }

            entry["abilityScoreImprovement"] = asi;
            entry["features"] = Array(level.FeatureIndexes.Select(index =>
            {
                listed.Add(index);
                return Feature(index, c.Index, null, level.Level, withLevel: false);
            }));
            if (level.SpellSlots.Any(s => s != 0))
            {
                entry["spellSlots"] = new JsonArray(level.SpellSlots.Select(s => (JsonNode)s).ToArray());
            }

            Put(entry, "cantripsKnown", level.CantripsKnown);
            Put(entry, "spellsKnown", level.SpellsKnown);
            if (JsonNode.Parse(level.ClassSpecificJson) is JsonObject { Count: > 0 } specific)
            {
                entry["classSpecific"] = specific;
            }

            levelArray.Add(entry);
        }

        json["levels"] = levelArray;
        var subclasses = catalog.Subclasses.Where(s => s.ClassIndex == c.Index).Select(s => Subclass(s, listed)).ToList();

        Put(json, "features", Array(catalog.Features
            .Where(f => f.ClassIndex == c.Index && f.SubclassIndex is null && !listed.Contains(f.Index))
            .Select(f => Feature(f.Index, c.Index, null, f.Level, withLevel: true))));
        Put(json, "levelChoices", LevelChoices(c.Index, null));
        json["subclasses"] = Array(subclasses);
        return json;
    }

    private HashSet<int> AsiLevels(string classIndex) =>
        levelChoicesFile["rules"]!.AsArray()
            .Select(r => r!.AsObject())
            .Where(r => r["classIndex"]!.GetValue<string>() == classIndex && r["subclassIndex"] is null && r["kind"]!.GetValue<string>() == "AsiOrFeat")
            .Select(r => r["level"]!.GetValue<int>())
            .ToHashSet();
}
