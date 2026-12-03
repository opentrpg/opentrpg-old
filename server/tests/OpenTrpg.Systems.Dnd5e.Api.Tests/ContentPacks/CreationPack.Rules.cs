using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static partial class CreationPack
{
    private static JsonArray StarterRules() =>
    [
        new JsonObject
        {
            ["index"] = $"{Id}-dotes-iniciales",
            ["kind"] = "starterFeats",
            ["name"] = "Starter feats",
            ["description"] = new JsonArray("A starter feat at level 1."),
        },
    ];
}
