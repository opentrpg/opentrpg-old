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

    private static JsonObject Creature(BeastDto b)
    {
        if (b.Reactions.Count > 0 || b.LegendaryActions.Count > 0 || b.Subtype is not null)
        {
            throw new InvalidOperationException($"Creature '{b.Index}': the SRD beasts have no reactions, legendary actions nor subtype.");
        }

        static JsonObject Numbers(IReadOnlyDictionary<string, int> values) =>
            new(values.Select(v => KeyValuePair.Create(v.Key, (JsonNode?)v.Value)));

        static JsonObject? Save(BeastSaveDto? save) => save is null ? null : Obj(("dc", save.Dc), ("ability", save.Ability));

        var json = Obj(("index", b.Index), ("name", b.Name), ("size", b.Size), ("type", b.Type));
        Put(json, "alignment", b.Alignment);
        json["armorClass"] = b.ArmorClass;
        Put(json, "armorClassType", b.ArmorClassType);
        json["hitPoints"] = b.HitPoints;
        Put(json, "hitDice", b.HitDice);
        Put(json, "hitPointsRoll", b.HitPointsRoll);
        json["speed"] = Numbers(b.Speeds.ToDictionary(e => e.Key, e => e.Value.Value, StringComparer.Ordinal));
        json["abilities"] = Numbers(b.Abilities);
        Put(json, "savingThrows", b.SavingThrows.Count == 0 ? null : Numbers(b.SavingThrows));
        Put(json, "skills", b.Skills.Count == 0 ? null : Numbers(b.Skills));
        Put(json, "damageVulnerabilities", Strings(b.DamageVulnerabilities));
        Put(json, "damageResistances", Strings(b.DamageResistances));
        Put(json, "damageImmunities", Strings(b.DamageImmunities));
        Put(json, "conditionImmunities", Strings(b.ConditionImmunities));
        Put(json, "senses", b.Senses.Count == 0 ? null : new JsonObject(b.Senses.Select(s => KeyValuePair.Create(s.Key, (JsonNode?)s.Value))));
        json["passivePerception"] = b.PassivePerception;
        Put(json, "languages", b.Languages);
        json["challengeRating"] = b.ChallengeRating;
        json["xp"] = b.Xp;
        json["proficiencyBonus"] = b.ProficiencyBonus;
        Put(json, "traits", Array(b.Traits.Select(t =>
        {
            var trait = Obj(("name", t.Name), ("description", t.Description));
            Put(trait, "save", Save(t.Save));
            return trait;
        })));
        Put(json, "actions", Array(b.Actions.Select(a =>
        {
            var action = Obj(("name", a.Name), ("description", a.Description));
            Put(action, "attackBonus", a.AttackBonus);
            Put(action, "damage", Array(a.Damage.Select(d =>
            {
                var damage = Obj(("dice", d.Dice));
                Put(damage, "type", d.Type);
                return damage;
            })));
            Put(action, "save", Save(a.Save));
            Put(action, "multiattack", a.IsMultiattack ? true : null);
            return action;
        })));
        Put(json, "description", b.Description is null ? null : Strings([b.Description]));
        return json;
    }
}
