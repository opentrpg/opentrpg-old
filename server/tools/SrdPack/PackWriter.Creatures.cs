using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal sealed partial class PackWriter
{
    private static JsonObject Creature(CreatureDto b)
    {
        static JsonObject Numbers(IReadOnlyDictionary<string, int> values) =>
            new(values.Select(v => KeyValuePair.Create(v.Key, (JsonNode?)v.Value)));

        var json = Obj(("index", b.Index), ("name", b.Name), ("size", b.Size), ("type", b.Type));
        Put(json, "subtype", b.Subtype);
        Put(json, "alignment", b.Alignment);
        json["armorClass"] = b.ArmorClass;
        Put(json, "armorClassType", b.ArmorClassType);
        json["hitPoints"] = b.HitPoints;
        Put(json, "hitDice", b.HitDice);
        Put(json, "hitPointsRoll", b.HitPointsRoll);
        json["speed"] = new JsonObject(b.Speeds.Select(s => KeyValuePair.Create(s.Key, s.Value.Tags.Count == 0
            ? (JsonNode?)s.Value.Value
            : Obj(("value", s.Value.Value), ("tags", Strings(s.Value.Tags))))));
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
            Put(trait, "save", CreatureSave(t.Save));
            Put(trait, "usage", CreatureUsage(t.Usage));
            return trait;
        })));
        Put(json, "actions", CreatureActions(b.Actions));
        Put(json, "reactions", CreatureActions(b.Reactions));
        Put(json, "legendaryActions", CreatureActions(b.LegendaryActions));
        Put(json, "description", b.Description is null ? null : Strings([b.Description]));
        return json;
    }

    private static JsonArray CreatureActions(IEnumerable<CreatureActionDto> actions) => Array(actions.Select(a =>
    {
        var action = Obj(("name", a.Name), ("description", a.Description));
        Put(action, "attackBonus", a.AttackBonus);
        Put(action, "damage", Array(a.Damage.Select(d =>
        {
            var damage = Obj(("dice", d.Dice));
            Put(damage, "type", d.Type);
            return damage;
        })));
        Put(action, "save", CreatureSave(a.Save));
        Put(action, "multiattack", a.IsMultiattack ? true : null);
        Put(action, "usage", CreatureUsage(a.Usage));
        return (JsonNode)action;
    }));

    private static JsonObject? CreatureUsage(CreatureUsageDto? usage)
    {
        if (usage is null)
        {
            return null;
        }

        var json = new JsonObject();
        Put(json, "max", usage.Max);
        Put(json, "recharge", usage.Recharge);
        Put(json, "rechargeRoll", usage.RechargeRoll is { } roll ? Obj(("dice", roll.Dice), ("min", roll.Min)) : null);
        return json;
    }

    private static JsonObject? CreatureSave(CreatureSaveDto? save) => save is null ? null : Obj(("dc", save.Dc), ("ability", save.Ability));
}
