using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public sealed class EntityApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed record EntityScenario(CampaignScenario Campaign, SignedInUser Copilot, CharacterDetailDto Hero, CharacterDetailDto Mate);

public partial class EntityEndpointsTests
{
    private const string Vehicle = "coloso-ejemplo";

    private const string Form = "forma-ejemplo";

    private static readonly SemaphoreSlim SeedLock = new(1, 1);

    private static readonly JsonObject VehicleRule = new()
    {
        ["key"] = Vehicle,
        ["kind"] = "vehicle",
        ["name"] = "Coloso de ejemplo",
        ["types"] = new JsonArray("construct"),
        ["statBlock"] = new JsonObject { ["size"] = "Large", ["armorClass"] = "13+owner:mod:int", ["hitPoints"] = "10*owner:classLevel", ["speed"] = new JsonObject { ["walk"] = 35 } },
        ["seats"] = new JsonArray(
            new JsonObject { ["key"] = "mando", ["role"] = "pilot", ["sizes"] = new JsonArray("Small", "Medium"), ["enter"] = new JsonObject { ["cost"] = "halfMovement" }, ["cover"] = "total" },
            new JsonObject { ["key"] = "banco", ["role"] = "passenger", ["fromLevel"] = 10, ["enter"] = new JsonObject { ["cost"] = "action" } }),
        ["sharedDamage"] = new JsonArray(new JsonObject { ["role"] = "pilot", ["fraction"] = "1/2" }),
        ["repairs"] = new JsonObject
        {
            ["quick"] = new JsonObject { ["time"] = "1 minute", ["speedFraction"] = "1/2" },
            ["shortRest"] = new JsonObject { ["hitDice"] = "owner", ["perDie"] = "die+owner:mod:int" },
            ["longRest"] = "full",
        },
        ["replacement"] = new JsonObject { ["cost"] = new JsonObject { ["amount"] = 400, ["currency"] = "po" } },
    };

    private static readonly JsonObject FormRule = new()
    {
        ["key"] = Form,
        ["kind"] = "form",
        ["name"] = "Forma de ejemplo",
        ["forms"] = new JsonObject { ["creatureIndexes"] = new JsonArray("wolf") },
    };

    private async Task<EntityScenario> ScenarioAsync()
    {
        await SeedLock.WaitAsync();
        try
        {
            await factory.WithDbAsync(async db =>
            {
                await db.Database.ExecuteSqlRawAsync("UPDATE \"CatalogFeatures\" SET \"EntityJson\" = {0} WHERE \"Index\" = 'second-wind'", VehicleRule.ToJsonString());
                await db.Database.ExecuteSqlRawAsync("UPDATE \"CatalogFeatures\" SET \"EntityJson\" = {0} WHERE \"Index\" = 'action-surge-1-use'", FormRule.ToJsonString());
            });
        }
        finally
        {
            SeedLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        var copilot = await factory.CreateSignedInUserAsync("Copilot User");
        await s.Owner.AddMemberAsync(s.CampaignId, copilot, CampaignScenario.PlayerRole);
        return new EntityScenario(s, copilot, await HeroAsync(s, s.Player, "Piloto", 3), await HeroAsync(s, copilot, "Copiloto", 1));
    }

    private static async Task<CharacterDetailDto> HeroAsync(CampaignScenario s, SignedInUser player, string name, int level)
    {
        var hero = await player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex = "fighter", level } },
            baseAbilities = new { str = 14, dex = 12, con = 14, @int = 16, wis = 10, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        return await player.GetCharacterAsync(hero.Id);
    }

    private static string Url(Guid characterId) => $"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/entities";

    private static async Task<T> OkAsync<T>(Task<HttpResponseMessage> call)
    {
        var response = await call;
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>())!;
    }

    private static async Task<CharacterEntityDto> CreateVehicleAsync(EntityScenario e) =>
        Assert.Single((await OkAsync<CharacterDetailDto>(e.Campaign.Player.Client.PostAsJsonAsync(Url(e.Hero.Id), new { key = Vehicle }))).System().Entities!);

    private static Task<HttpResponseMessage> EnterAsync(SignedInUser user, Guid characterId, Guid entityId, string seat) =>
        user.Client.PostAsync($"{Url(characterId)}/{entityId}/seats/{seat}/enter", null);

    private static Task<HttpResponseMessage> HitPointsAsync(SignedInUser user, Guid ownerId, Guid entityId, object body) =>
        user.Client.PostAsJsonAsync($"{Url(ownerId)}/{entityId}/hp", body);
}
