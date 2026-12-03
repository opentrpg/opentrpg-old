using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private static void WithRenamedColumns(string table, JsonObject row)
    {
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
}
