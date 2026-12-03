using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private static JsonObject Item(string index, Dnd5eItemData data)
    {
        if (data.Effects.Count > 0 || data.SystemDataJson is not null)
        {
            throw new InvalidOperationException($"Item '{index}': the SRD items have no effects nor system data.");
        }

        var json = Obj(("index", index), ("name", data.Name), ("category", data.Category.ToString()));
        Put(json, "subcategory", data.Subcategory);
        Put(json, "rarity", data.Rarity?.ToString());
        Put(json, "requiresAttunement", data.RequiresAttunement ? true : null);
        Put(json, "costCp", data.Cost);
        Put(json, "weightLb", data.WeightLb);
        Put(json, "damageDice", data.DamageDice);
        Put(json, "damageType", data.DamageType);
        Put(json, "versatileDice", data.VersatileDice);
        Put(json, "properties", Strings(data.Properties));
        Put(json, "rangeNormal", data.RangeNormal);
        Put(json, "rangeLong", data.RangeLong);
        Put(json, "armorClassBase", data.ArmorClassBase);
        Put(json, "addDexModifier", data.AddDexModifier);
        Put(json, "maxDexBonus", data.MaxDexBonus);
        Put(json, "strengthMinimum", data.StrengthMinimum);
        Put(json, "stealthDisadvantage", data.StealthDisadvantage ? true : null);
        Put(json, "description", Strings(data.Description));
        Put(json, "modifiers", Array(data.Modifiers.Select(m =>
        {
            var modifier = Obj(("kind", m.Kind.ToString()));
            Put(modifier, "target", m.Target);
            modifier["value"] = m.Value;
            return modifier;
        })));
        Put(json, "contents", Array((SrdDataset.PackContents.GetValueOrDefault(index) ?? []).Select(StartingItem)));
        Put(json, "localized", data.Category.ToString() == "Tool" ? SrdToolNames.Localized(index) : null);
        return json;
    }

    private static JsonObject Spell(SpellDefinition s)
    {
        var json = Obj(
            ("index", s.Index),
            ("name", s.Name),
            ("level", s.Level),
            ("school", s.School.ToLowerInvariant()),
            ("castingTime", s.CastingTime),
            ("range", s.Range),
            ("components", Strings(s.Components)));
        Put(json, "material", s.Material);
        json["duration"] = s.Duration;
        Put(json, "concentration", s.Concentration ? true : null);
        Put(json, "ritual", s.Ritual ? true : null);
        json["description"] = Strings(s.Description);
        Put(json, "higherLevel", Strings(s.HigherLevel));
        Put(json, "classes", Strings(s.ClassIndexes));
        Put(json, "subclasses", Strings(s.SubclassIndexes));
        Put(json, "attackType", s.AttackType);
        if (s.DamageJson is not null)
        {
            var parts = JsonNode.Parse(s.DamageJson)!.AsArray();
            json["damage"] = parts.Count == 1 ? Compact(parts[0]!.DeepClone()) : Compact(parts.DeepClone());
        }

        if (s.HealJson is not null)
        {
            json["healAtSlotLevel"] = JsonNode.Parse(s.HealJson);
        }

        Put(json, "dcAbility", s.DcAbility);
        json["category"] = s.Category.ToString();
        return json;
    }
}
