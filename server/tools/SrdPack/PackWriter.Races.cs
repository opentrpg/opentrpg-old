using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private static JsonObject Trait(TraitDefinition t)
    {
        var json = Obj(("index", t.Index), ("name", t.Name), ("description", Strings(t.Description)));
        Put(json, "races", Strings(t.RaceIndexes));
        Put(json, "subraces", Strings(t.SubraceIndexes));
        return json;
    }

    private JsonObject Race(RaceDefinition r)
    {
        if (r.HeightWeightJson is not null)
        {
            throw new InvalidOperationException($"Race '{r.Index}': the SRD races have no height and weight table.");
        }

        var json = Obj(("index", r.Index), ("name", r.Name), ("speed", r.Speed), ("size", r.Size));
        Put(json, "sizeDescription", r.SizeDescription);
        json["abilityBonuses"] = Array(JsonSerializer.Deserialize<List<AbilityBonus>>(r.AbilityBonusesJson, Web)!.Select(b => Obj(("ability", b.Ability), ("bonus", b.Bonus))));
        Put(json, "languages", Strings(r.Languages));
        Put(json, "age", r.Age);
        Put(json, "alignment", r.Alignment);
        Put(json, "traits", Strings(r.TraitIndexes));
        var subraces = catalog.Subraces.Where(s => s.RaceIndex == r.Index).ToList();
        if (!subraces.Select(s => s.Index).SequenceEqual(r.SubraceIndexes))
        {
            throw new InvalidOperationException($"Race '{r.Index}': its subraces are not those that point to it.");
        }

        Put(json, "subraces", Array(subraces.Select(Subrace)));
        Put(json, "choices", Choices(r.ChoicesJson));
        Put(json, "resistances", Strings(r.Resistances));
        Put(json, "grants", r.GrantsJson is null ? null : Compact(JsonNode.Parse(r.GrantsJson)));
        json["localized"] = SrdRaceNames.Localized(r.Index);
        return json;
    }

    private static JsonObject Subrace(SubraceDefinition s)
    {
        if (s.Speed is not null || s.HeightWeightJson is not null)
        {
            throw new InvalidOperationException($"Subrace '{s.Index}': the SRD subraces do not change speed nor height.");
        }

        var json = Obj(("index", s.Index), ("name", s.Name));
        Put(json, "description", s.Description);
        json["abilityBonuses"] = Array(JsonSerializer.Deserialize<List<AbilityBonus>>(s.AbilityBonusesJson, Web)!.Select(b => Obj(("ability", b.Ability), ("bonus", b.Bonus))));
        Put(json, "traits", Strings(s.TraitIndexes));
        Put(json, "choices", Choices(s.ChoicesJson));
        Put(json, "resistances", Strings(s.Resistances));
        Put(json, "grants", s.GrantsJson is null ? null : Compact(JsonNode.Parse(s.GrantsJson)));
        json["localized"] = SrdRaceNames.Localized(s.Index);
        return json;
    }

    private static JsonObject? Choices(string? choicesJson)
    {
        if (choicesJson is null)
        {
            return null;
        }

        var choices = RaceChoices.Parse(choicesJson);
        static JsonArray Options(IEnumerable<OriginOption> options) =>
            Array(options.Select(o => o.Index == o.Name ? (JsonNode)o.Index : Obj(("index", o.Index), ("name", o.Name))));

        static JsonArray Groups(IReadOnlyList<GrantGroup> groups) => Array(groups.Select(g =>
        {
            var json = Obj(("key", g.Key));
            Put(json, "label", g.Label);
            Put(json, "fixed", Options(g.Fixed));
            if (g.Choose > 0)
            {
                json["choose"] = g.Choose;
            }

            Put(json, "from", Options(g.From));
            return (JsonNode)json;
        }));

        var result = new JsonObject();
        if (choices.AbilityBonuses is { } abilities)
        {
            result["abilityBonuses"] = Obj(("choose", abilities.Choose), ("amount", abilities.Amount), ("from", Options(abilities.From)));
        }

        Put(result, "skills", Groups(choices.Skills));
        Put(result, "languages", Groups(choices.Languages));
        Put(result, "tools", Groups(choices.Tools));
        if (choices.Cantrip is { } cantrip)
        {
            var json = Obj(("choose", cantrip.Choose), ("spellList", cantrip.SpellList));
            Put(json, "from", Options(cantrip.From));
            result["cantrip"] = json;
        }

        if (choices.Feats is { } feats)
        {
            result["feats"] = Obj(("choose", feats.Choose));
        }

        Put(result, "traitOptions", Array(choices.TraitOptions.Select(t => Obj(
            ("key", t.Key),
            ("name", t.Name),
            ("choose", t.Choose),
            ("options", Array(t.Options.Select(o =>
            {
                var option = Obj(("index", o.Index), ("name", o.Name), ("description", Strings(o.Description)));
                Put(option, "damageType", o.DamageType);
                if (o.BreathWeapon is { } breath)
                {
                    option["breathWeapon"] = Obj(
                        ("name", breath.Name),
                        ("area", breath.Area),
                        ("save", breath.SaveAbility),
                        ("damageByLevel", new JsonObject(breath.DamageByLevel
                            .OrderBy(d => d.Key)
                            .Select(d => KeyValuePair.Create(d.Key.ToString(CultureInfo.InvariantCulture), (JsonNode?)d.Value)))));
                }

                return option;
            })))))));
        return result;
    }

    private JsonObject Background(BackgroundDefinition b)
    {
        if (b.OptionalTablesJson is not null)
        {
            throw new InvalidOperationException($"Background '{b.Index}': the SRD backgrounds have no optional tables.");
        }

        var json = Obj(("index", b.Index), ("name", b.Name));
        Put(json, "featureName", b.FeatureName);
        Put(json, "featureDescription", Strings(b.FeatureDescription));
        Put(json, "startingEquipmentText", b.StartingEquipmentText);
        Put(json, "startingEquipment", b.StartingEquipment is { } equipment ? StartingEquipment(equipment) : null);
        Put(json, "choices", Choices(b.ChoicesJson));
        if (b.Personality is { } personality)
        {
            json["personality"] = Obj(
                ("traits", TableEntries(personality.Traits)),
                ("ideals", TableEntries(personality.Ideals)),
                ("bonds", TableEntries(personality.Bonds)),
                ("flaws", TableEntries(personality.Flaws)));
        }

        return json;
    }

    private static JsonArray TableEntries(IReadOnlyList<BackgroundTableEntry> entries) =>
        Array(entries.Select(e => e.Tags.Count == 0
            ? (JsonNode)JsonValue.Create(e.Text)
            : Obj(("text", e.Text), ("tags", new JsonObject(e.Tags.OrderBy(t => t.Key, StringComparer.Ordinal).Select(t => KeyValuePair.Create(t.Key, (JsonNode?)t.Value)))))));
}
