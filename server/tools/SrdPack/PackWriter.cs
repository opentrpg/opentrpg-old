using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter(SrdCatalog catalog, IReadOnlyList<CreatureDto> creatures, JsonObject optionSetsFile, JsonObject levelChoicesFile)
{
    public const string Attribution =
        "This work includes material taken from the System Reference Document 5.1 (“SRD 5.1”) by Wizards of the Coast LLC "
        + "and available at https://dnd.wizards.com/resources/systems-reference-document. The SRD 5.1 is licensed under the "
        + "Creative Commons Attribution 4.0 International License available at https://creativecommons.org/licenses/by/4.0/legalcode.";

    private static readonly JsonSerializerOptions Web = new(JsonSerializerDefaults.Web);

    public JsonObject Write()
    {
        var pack = new JsonObject
        {
            ["formatVersion"] = 1,
            ["system"] = Dnd5eCatalogSources.SystemId,
            ["id"] = Dnd5eCatalogSources.Srd,
            ["name"] = Dnd5eCatalogSources.SrdName,
            ["version"] = string.Empty,
            ["edition"] = "5.1",
            ["attribution"] = Attribution,
            ["defaultProvenance"] = new JsonObject { ["book"] = "System Reference Document 5.1" },
        };
        pack["skills"] = Array(catalog.Skills.Select(Skill));
        pack["reference"] = Reference();
        pack["conditions"] = Array(catalog.Conditions.Select(c => Obj(("index", c.Index), ("name", c.Name), ("description", Strings(c.Description)))));
        pack["hitPointModes"] = new JsonArray(
            Obj(("index", "roll"), ("kind", "roll"), ("name", "Roll the Hit Die")),
            Obj(("index", "fixed"), ("kind", "fixed"), ("name", "Fixed value")));
        pack["optionSets"] = OptionSets();
        pack["classes"] = Array(catalog.Classes.Select(Class));
        pack["items"] = Array(catalog.Items.Select(i => Item(i.Index, i.Data)));
        pack["spells"] = Array(catalog.Spells.Select(Spell));
        pack["traits"] = Array(catalog.Traits.Select(Trait));
        pack["races"] = Array(catalog.Races.Select(Race));
        pack["backgrounds"] = Array(catalog.Backgrounds.Select(Background));
        pack["creatures"] = Array(creatures.Select(Creature));
        SrdText.BoldHeadings(pack);
        return pack;
    }

    private static JsonObject Skill(SkillDefinition s) =>
        Obj(("index", s.Index), ("name", s.Name), ("ability", s.AbilityIndex), ("description", Strings(s.Description)), ("localized", SrdSkillNames.Localized(s.Index)));

    private JsonObject Reference()
    {
        JsonArray Kind(string kind) => Array(catalog.ReferenceEntries.Where(e => e.Kind == kind).Select(e =>
        {
            var entry = Obj(("index", e.Index), ("name", e.Name), ("description", Strings(JsonSerializer.Deserialize<List<string>>(e.DescriptionJson) ?? [])));
            if (kind == ReferenceEntry.EquipmentCategories)
            {
                var category = catalog.EquipmentCategories.SingleOrDefault(c => c.Index == e.Index)
                    ?? throw new InvalidOperationException($"Equipment category '{e.Index}' has no row.");
                if (category.Name != e.Name)
                {
                    throw new InvalidOperationException($"Equipment category '{e.Index}': the name of the row and of the vocabulary differ.");
                }

                entry["items"] = Strings(category.ItemIndexes);
            }

            return entry;
        }));

        if (catalog.EquipmentCategories.Count != catalog.ReferenceEntries.Count(e => e.Kind == ReferenceEntry.EquipmentCategories))
        {
            throw new InvalidOperationException("Every equipment category must also be a vocabulary entry.");
        }

        return new JsonObject
        {
            ["languages"] = Kind(ReferenceEntry.Languages),
            ["weaponProperties"] = Kind(ReferenceEntry.WeaponProperties),
            ["equipmentCategories"] = Kind(ReferenceEntry.EquipmentCategories),
            ["damageTypes"] = Kind(ReferenceEntry.DamageTypes),
            ["magicSchools"] = Kind(ReferenceEntry.MagicSchools),
            ["tools"] = Kind(ReferenceEntry.Tools),
        };
    }

    private JsonArray OptionSets() =>
        Array(optionSetsFile["sets"]!.AsArray().Select(set => Compact(set!.DeepClone())!.AsObject()));

    private static JsonObject Obj(params (string Key, object? Value)[] properties)
    {
        var json = new JsonObject();
        foreach (var (key, value) in properties)
        {
            json[key] = ToNode(value);
        }

        return json;
    }

    private static void Put(JsonObject json, string key, object? value)
    {
        var node = ToNode(value);
        if (node is null || node is JsonArray { Count: 0 } || node is JsonObject { Count: 0 }
            || (node is JsonValue v && v.GetValueKind() == JsonValueKind.String && v.GetValue<string>().Length == 0))
        {
            return;
        }

        json[key] = node;
    }

    private static JsonNode? ToNode(object? value) => value switch
    {
        null => null,
        JsonNode node => node,
        _ => JsonSerializer.SerializeToNode(value),
    };

    private static JsonArray Array(IEnumerable<JsonNode> nodes) => new(nodes.ToArray());

    private static JsonArray Strings(IEnumerable<string> values) => new(values.Select(v => (JsonNode)JsonValue.Create(v)).ToArray());

    private static JsonNode? Compact(JsonNode? node)
    {
        switch (node)
        {
            case JsonObject o:
                var result = new JsonObject();
                foreach (var (key, value) in o)
                {
                    if (value is not null)
                    {
                        result[key] = Compact(value.DeepClone());
                    }
                }

                return result;
            case JsonArray a:
                return new JsonArray(a.Select(e => Compact(e?.DeepClone())).ToArray());
            default:
                return node?.DeepClone();
        }
    }
}
