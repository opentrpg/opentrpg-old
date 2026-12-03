using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private static void WithRenamedColumns(string table, JsonObject row)
    {
        if (table == nameof(FeatureDefinition) && row[nameof(FeatureDefinition.ResourceJson)] is JsonObject resource)
        {
            WithSingleDice(resource);
        }

        if (table is nameof(RaceDefinition) or nameof(SubraceDefinition) or nameof(BackgroundDefinition) && row["ChoicesJson"] is JsonObject choices)
        {
            WithSingleChoiceGroups(table, row, choices);
        }

        if (table == nameof(RaceDefinition) && row[nameof(RaceDefinition.ChoicesJson)]?["traitOptions"] is JsonArray traits)
        {
            foreach (var breath in traits.SelectMany(t => t?["options"]?.AsArray() ?? []).Select(o => o?["breathWeapon"]).OfType<JsonObject>())
            {
                breath["damageAtCharacterLevel"] = breath["damageByLevel"]?.DeepClone();
                breath.Remove("damageByLevel");
            }
        }

        if (table == nameof(LevelChoiceRule))
        {
            row["Replaces"] = row[nameof(LevelChoiceRule.ReplacePolicy)]?.GetValue<string>() == ChoiceReplace.EveryLevel;
            row.Remove(nameof(LevelChoiceRule.ReplacePolicy));
            row.Remove(nameof(LevelChoiceRule.ReplaceLevelsJson));
            row.Remove(nameof(LevelChoiceRule.ReplaceRest));
            row.Remove(nameof(LevelChoiceRule.ReplaceCount));
        }
        else if (table == nameof(BackgroundDefinition) && row[nameof(BackgroundDefinition.PersonalityJson)] is JsonObject personality)
        {
            foreach (var list in new[] { "traits", "bonds", "flaws" })
            {
                if (personality[list] is JsonArray entries)
                {
                    personality[list] = new JsonArray(entries.Select(e => (JsonNode?)JsonValue.Create(e?["text"]?.GetValue<string>())).ToArray());
                }
            }

            if (personality["ideals"] is JsonArray ideals)
            {
                personality["ideals"] = new JsonArray(ideals.Select(e => (JsonNode?)new JsonObject
                {
                    ["text"] = e?["text"]?.GetValue<string>(),
                    ["alignment"] = e?["tags"]?[BackgroundTableEntry.AlignmentTag]?.GetValue<string>(),
                }).ToArray());
            }
        }
    }

    private static void WithSingleChoiceGroups(string table, JsonObject row, JsonObject choices)
    {
        foreach (var kind in new[] { "skills", "languages", "tools" })
        {
            if (choices[kind] is not JsonArray groups)
            {
                continue;
            }

            var picks = groups.OfType<JsonObject>().Where(g => g["choose"]?.GetValue<int>() > 0).ToList();
            if (table == nameof(BackgroundDefinition) && kind == "skills")
            {
                row["SkillProficiencies"] = new JsonArray(groups.OfType<JsonObject>()
                    .SelectMany(g => g["fixed"]?.AsArray() ?? [])
                    .Select(f => (JsonNode?)JsonValue.Create(f?["name"]?.GetValue<string>()))
                    .ToArray());
            }

            choices[kind] = picks.Count == 0 ? null : new JsonObject { ["choose"] = picks[0]["choose"]!.DeepClone(), ["from"] = picks[0]["from"]?.DeepClone() };
        }
    }

    private static void WithSingleDice(JsonObject resource)
    {
        if (resource["dice"] is JsonValue dice && dice.GetValue<string>().StartsWith("1d", StringComparison.Ordinal))
        {
            resource["dice"] = dice.GetValue<string>()[1..];
        }

        if (resource["diceByLevel"] is JsonObject table)
        {
            foreach (var (level, value) in table.ToList())
            {
                table[level] = value?.GetValue<string>()[1..];
            }
        }
    }
}
