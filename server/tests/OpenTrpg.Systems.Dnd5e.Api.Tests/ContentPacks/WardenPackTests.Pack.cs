using System.Net;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed partial class WardenPackTests
{
    private const string PackId = "warden-example";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static bool _imported;

    private static string I(string name) => $"{PackId}-{name}";

    private static JsonArray Levels()
    {
        var levels = new JsonArray();
        for (var level = 1; level <= 20; level++)
        {
            levels.Add(new JsonObject { ["level"] = level, ["spellSlots"] = new JsonArray(level == 1 ? 0 : 2) });
        }

        return levels;
    }

    private static JsonNode Pack() => new JsonObject
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Warden example",
        ["version"] = "1",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["index"] = I("warden"),
            ["name"] = "Warden",
            ["hitDie"] = 10,
            ["savingThrows"] = new JsonArray("wis", "con"),
            ["proficiencies"] = new JsonObject { ["armor"] = new JsonArray("Light Armor"), ["weapons"] = new JsonArray("Simple Weapons") },
            ["skillChoices"] = new JsonObject { ["choose"] = 2, ["from"] = new JsonArray("athletics", "history", "insight", "persuasion") },
            ["description"] = new JsonArray("Fictitious class."),
            ["multiclassing"] = new JsonObject(),
            ["spellcastingAbility"] = "wis",
            ["multiclassSpellcasting"] = "half",
            ["spellPreparation"] = "prepared",
            ["spellList"] = new JsonArray(new JsonObject { ["class"] = "paladin" }),
            ["levels"] = Levels(),
            ["subclassFlavor"] = "Oath",
            ["subclassLevel"] = 1,
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = I("oath-of-stone"),
                ["name"] = "Oath of Stone",
                ["description"] = new JsonArray("Fictitious subclass."),
            }),
            ["levelChoices"] = new JsonArray(new JsonObject
            {
                ["level"] = 1,
                ["key"] = "game",
                ["name"] = "Gaming set",
                ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Juego de mesa" } },
                ["kind"] = "Tool",
                ["choose"] = 1,
            }),
        }),
    };

    private async Task<CampaignScenario> ScenarioAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportLock.WaitAsync();
        try
        {
            if (!_imported)
            {
                var imported = await admin.PostAsync("/api/v1/admin/content-packs", new StringContent(Pack().ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(imported.StatusCode == HttpStatusCode.Created, await imported.Content.ReadAsStringAsync());
                _imported = true;
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(PackId);
        return s;
    }
}
