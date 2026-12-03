using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private JsonObject Subclass(SubclassDefinition s, HashSet<string> listed)
    {
        if (s.SpellcastingJson is not null || s.ExpandedSpellListJson is not null)
        {
            throw new InvalidOperationException($"Subclass '{s.Index}': the SRD subclasses have no pack-only fields.");
        }

        var json = Obj(("index", s.Index), ("name", s.Name), ("flavor", s.Flavor), ("description", Strings(s.Description)));
        var levels = new JsonArray();
        foreach (var level in catalog.SubclassLevels.Where(l => l.SubclassIndex == s.Index).OrderBy(l => l.Level))
        {
            if (level.Index != $"{s.Index}-{level.Level}" || level.GrantsJson is not null)
            {
                throw new InvalidOperationException($"Subclass level '{level.Index}' cannot be written as a pack level.");
            }

            levels.Add(Obj(("level", level.Level), ("features", Array(level.FeatureIndexes.Select(index =>
            {
                listed.Add(index);
                return Feature(index, s.ClassIndex, s.Index, level.Level, withLevel: false);
            })))));
        }

        var armor = SrdSubclassProficiencies.ArmorOf(s.Index);
        var spells = SrdDataset.SubclassSpells.GetValueOrDefault(s.Index) ?? [];
        if (armor.Count + spells.Count > 0)
        {
            var first = levels.FirstOrDefault()?.AsObject() ?? throw new InvalidOperationException($"Subclass '{s.Index}' has grants but no levels.");
            var from = first["level"]!.GetValue<int>();
            var grants = new JsonObject();
            Put(grants, "armor", armor.Count > 0 ? Array(armor.Select(a => (JsonNode)a)) : null);
            Put(grants, "spells", spells.Count > 0 ? Array(spells.Select(spell =>
            {
                var granted = Obj(("index", spell.Spell));
                Put(granted, "minLevel", spell.Level > from ? spell.Level : null);
                return (JsonNode)granted;
            })) : null);
            first["grants"] = grants;
        }

        json["levels"] = levels;
        Put(json, "features", Array(catalog.Features
            .Where(f => f.SubclassIndex == s.Index && !listed.Contains(f.Index))
            .Select(f =>
            {
                listed.Add(f.Index);
                return Feature(f.Index, s.ClassIndex, s.Index, f.Level, withLevel: true);
            })));
        Put(json, "levelChoices", LevelChoices(s.ClassIndex, s.Index));
        Put(json, "panel", SrdClassPanels.ForSubclass(s.Index));
        return json;
    }

    private JsonObject Feature(string index, string classIndex, string? subclassIndex, int level, bool withLevel)
    {
        var feature = catalog.Features.SingleOrDefault(f => f.Index == index)
            ?? throw new InvalidOperationException($"Feature '{index}' does not exist.");
        if (feature.ClassIndex != classIndex || feature.Level != level)
        {
            throw new InvalidOperationException($"Feature '{index}' is listed by a level of another class or level.");
        }

        if (feature.SubclassIndex != subclassIndex)
        {
            Console.Error.WriteLine($"warning: feature '{index}' is listed by {subclassIndex ?? classIndex} {level} but the dataset gives it the subclass '{feature.SubclassIndex ?? "(none)"}'; the pack follows the level.");
        }

        if (feature.ResourceJson is not null || feature.CompanionJson is not null || feature.ModifiersJson is not null)
        {
            throw new InvalidOperationException($"Feature '{index}': the SRD features have no pack-only fields.");
        }

        var json = Obj(("index", feature.Index), ("name", feature.Name));
        if (withLevel)
        {
            json["level"] = feature.Level;
        }

        json["description"] = Strings(feature.Description);
        Put(json, "resource", SrdClassResources.For(feature.Index));
        Put(json, "modifiers", SrdClassModifiers.For(feature.Index));
        return json;
    }

    private JsonArray LevelChoices(string classIndex, string? subclassIndex) =>
        Array(levelChoicesFile["rules"]!.AsArray()
            .Select(r => r!.AsObject())
            .Where(r => r["classIndex"]!.GetValue<string>() == classIndex && r["subclassIndex"]?.GetValue<string>() == subclassIndex)
            .Select(r =>
            {
                var rule = new JsonObject();
                foreach (var (name, value) in Compact(r.DeepClone())!.AsObject())
                {
                    if (name == "replaces")
                    {
                        if (value?.GetValue<bool>() == true)
                        {
                            rule["replace"] = Obj(("policy", ChoiceReplace.EveryLevel));
                        }
                    }
                    else if (name is not ("classIndex" or "subclassIndex"))
                    {
                        rule[name] = value?.DeepClone();
                    }
                }

                return rule;
            }));

    private static JsonObject StartingEquipment(StartingEquipment equipment)
    {
        var json = new JsonObject();
        Put(json, "fixed", Array(equipment.Fixed.Select(StartingItem)));
        Put(json, "choices", Array(equipment.Choices.Select(choice => Obj(
            ("description", choice.Description),
            ("choose", choice.Choose),
            ("options", Array(choice.Options.Select(option =>
            {
                var o = Obj(("label", option.Label));
                Put(o, "items", Array(option.Items.Select(StartingItem)));
                Put(o, "categories", Array(option.Categories.Select(p => Obj(("category", p.Category), ("choose", p.Choose)))));
                return o;
            })))))));
        if (equipment.Gold is { } gold)
        {
            json["gold"] = Obj(("dice", gold.Dice), ("multiplier", gold.Multiplier));
        }

        Put(json, "fixedGoldCp", equipment.FixedGoldCp);
        return json;
    }

    private static JsonObject StartingItem(StartingItem item)
    {
        if (item.Contents is { Count: > 0 } contents
            && !contents.SequenceEqual(SrdDataset.PackContents.GetValueOrDefault(item.Item) ?? []))
        {
            throw new InvalidOperationException($"Starting item '{item.Item}': its contents are not those of the item.");
        }

        var json = Obj(("item", item.Item), ("quantity", item.Quantity));
        Put(json, "name", item.Name);
        return json;
    }
}
