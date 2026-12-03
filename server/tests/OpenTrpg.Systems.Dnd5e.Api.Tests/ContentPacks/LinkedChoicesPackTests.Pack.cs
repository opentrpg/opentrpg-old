using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class LinkedChoicesPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed partial class LinkedChoicesPackTests(LinkedChoicesPackApiFactory factory) : IClassFixture<LinkedChoicesPackApiFactory>
{
    private const string PackId = "vinculos-ejemplo";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private static readonly object Scores = new { str = 13, dex = 14, con = 14, @int = 10, wis = 10, cha = 10 };

    private static bool _imported;

    private static string I(string name) => $"{PackId}-{name}";

    private static string Guild(string key) => $"{I("gremio-marea")}/{key}";

    private static JsonObject Opt(string index, string name, string? parent = null) => parent is null
        ? new JsonObject { ["index"] = I(index), ["name"] = name }
        : new JsonObject { ["index"] = I(index), ["name"] = name, ["parent"] = I(parent) };

    private static JsonObject Choice(string key, string kind, string? setId = null, int choose = 1, JsonObject? linkedTo = null)
    {
        var choice = new JsonObject { ["key"] = key, ["name"] = key, ["kind"] = kind, ["choose"] = choose };
        if (setId is not null)
        {
            choice["setId"] = I(setId);
        }

        if (linkedTo is not null)
        {
            choice["linkedTo"] = linkedTo;
        }

        return choice;
    }

    private static JsonObject Link(string choice, string rule) => new() { ["choice"] = choice, ["rule"] = rule };

    private static JsonObject Pack() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Vínculos de ejemplo",
        ["version"] = "1",
        ["optionSets"] = new JsonArray(
            new JsonObject { ["setId"] = I("escuelas"), ["name"] = "Escuelas", ["options"] = new JsonArray(Opt("escuela-marea", "Escuela de la marea"), Opt("escuela-ceniza", "Escuela de la ceniza")) },
            new JsonObject
            {
                ["setId"] = I("estilos"),
                ["name"] = "Estilos",
                ["options"] = new JsonArray(
                    Opt("estilo-ola", "Estilo de la ola", "escuela-marea"),
                    Opt("estilo-resaca", "Estilo de la resaca", "escuela-marea"),
                    Opt("estilo-brasa", "Estilo de la brasa", "escuela-ceniza"),
                    Opt("estilo-humo", "Estilo del humo", "escuela-ceniza")),
            },
            new JsonObject
            {
                ["setId"] = I("gremios"),
                ["name"] = "Gremios",
                ["options"] = new JsonArray(new JsonObject
                {
                    ["index"] = I("gremio-marea"),
                    ["name"] = "Gremio de la marea",
                    ["choices"] = new JsonArray(Choice("escuela", "OptionSet", "escuelas"), Choice("estilo", "OptionSet", "estilos", linkedTo: Link("escuela", "within"))),
                    ["levelChoices"] = new JsonArray(new JsonObject
                    {
                        ["level"] = 3, ["key"] = "escuela", ["name"] = "Cambiar escuela", ["kind"] = "OptionSet", ["setId"] = I("escuelas"), ["choose"] = 0,
                        ["replace"] = new JsonObject { ["policy"] = "everyLevel" },
                    }),
                }),
            }),
        ["feats"] = new JsonArray(new JsonObject
        {
            ["index"] = I("dote-tenaz"),
            ["name"] = "Dote tenaz",
            ["abilityIncrease"] = new JsonObject { ["amount"] = 1, ["from"] = new JsonArray() },
            ["choices"] = new JsonArray(Choice("salvacion", "SavingThrow", linkedTo: Link("abilityIncrease", "same"))),
        }),
        ["classes"] = new JsonArray(
            new JsonObject
            {
                ["extends"] = "fighter",
                ["levelChoices"] = new JsonArray(new JsonObject
                {
                    ["level"] = 2, ["key"] = "gremio", ["name"] = "Gremio", ["kind"] = "OptionSet", ["setId"] = I("gremios"), ["choose"] = 1,
                    ["replace"] = new JsonObject { ["policy"] = "everyLevel" },
                    ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Hermandad" } },
                }),
            },
            new JsonObject
            {
                ["extends"] = "wizard",
                ["levelChoices"] = new JsonArray(new JsonObject { ["level"] = 1, ["key"] = "gremio", ["name"] = "Gremio", ["kind"] = "OptionSet", ["setId"] = I("gremios"), ["choose"] = 1 }),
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
                var imported = await admin.PostAsync("/api/v1/admin/content-packs", Json(Pack()));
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

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private async Task<List<string>> ImportErrorsAsync(JsonNode pack)
    {
        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync("/api/v1/admin/content-packs", Json(pack));
        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        using var document = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static Task<HttpResponseMessage> LevelUpAsync(SignedInUser actor, Guid id, params object[] choices) =>
        actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { classIndex = "fighter", hitPointsRolled = 6, choices });

    private static async Task<CharacterDetailDto> LevelUpOkAsync(SignedInUser actor, Guid id, params object[] choices)
    {
        var response = await LevelUpAsync(actor, id, choices);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
