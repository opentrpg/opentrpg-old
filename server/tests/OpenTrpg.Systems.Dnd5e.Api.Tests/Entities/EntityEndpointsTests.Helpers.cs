using System.Net;
using System.Net.Http.Json;
using System.Text;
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
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private static readonly SemaphoreSlim ImportLock = new(1, 1);

    private async Task<EntityScenario> ScenarioAsync()
    {
        await ImportLock.WaitAsync();
        try
        {
            var admin = await factory.CreateAdminClientAsync();
            if (!(await admin.GetStringAsync(PacksUrl)).Contains(PackId, StringComparison.Ordinal))
            {
                var response = await admin.PostAsync(PacksUrl, new StringContent(EntityPack(VehicleRule(), FormRule()).ToJsonString(), Encoding.UTF8, "application/json"));
                Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
            }
        }
        finally
        {
            ImportLock.Release();
        }

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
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
            classes = new[] { new { classIndex = "fighter", subclassIndex = level >= 3 ? Subclass : null, level } },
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
