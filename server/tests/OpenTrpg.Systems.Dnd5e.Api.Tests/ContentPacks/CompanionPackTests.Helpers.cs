using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class CompanionPackTests
{
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private const string Subclass = "compas-ejemplo-guardian";

    private static readonly object Companion = new
    {
        beastFilter = new { maxChallengeRating = 0.25, sizes = new[] { "Medium", "Small" } },
        hitPoints = "max(beast, 4*classLevel)",
        proficiencyBonusFromCharacter = true,
        attackBonusFromCharacter = true,
    };

    private static object Pack(object companion) => new
    {
        formatVersion = 3,
        id = "compas-ejemplo",
        name = "Compañeros de Ejemplo",
        version = "1.0.0",
        classes = new[]
        {
            new
            {
                extends = "ranger",
                subclasses = new[]
                {
                    new
                    {
                        index = Subclass,
                        name = "Guardián de ejemplo",
                        flavor = "Arquetipo de explorador",
                        description = new[] { "Texto de ejemplo." },
                        levels = new[]
                        {
                            new
                            {
                                level = 3,
                                features = new[]
                                {
                                    new { index = "compas-ejemplo-vinculo", name = "Vínculo de ejemplo", description = new[] { "Texto de ejemplo: una bestia te acompaña." }, companion },
                                },
                            },
                        },
                    },
                },
            },
        },
    };

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if ((await admin.GetStringAsync(PacksUrl)).Contains("compas-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var response = await admin.PostAsync(PacksUrl, Json(Pack(Companion)));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
    }

    private static async Task<Guid> ActiveRangerWithWolfAsync(CampaignScenario s)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Guardiana");
        await PatchAsync(s, hero.Id, level: 3, subclass: Subclass, client: s.Player.Client);
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        var chosen = await PutAsync(s.Player.Client, hero.Id, "wolf", "Ceniza");
        Assert.True(chosen.StatusCode == HttpStatusCode.OK, await chosen.Content.ReadAsStringAsync());
        return hero.Id;
    }

    private static Task<HttpResponseMessage> PutAsync(HttpClient client, Guid id, string beastIndex, string name) =>
        client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/companion", new { beastIndex, name });

    private static async Task<CharacterDetailDto> HpAsync(HttpClient client, Guid id, object body)
    {
        var response = await client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/companion/hp", body);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }

    private static StringContent Json(object pack) => new(JsonSerializer.Serialize(pack), Encoding.UTF8, "application/json");

    private static async Task<CharacterDetailDto> PatchAsync(CampaignScenario s, Guid id, int level, string? subclass, HttpClient? client = null)
    {
        var patch = await (client ?? s.Dm.Client).PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/sheet", new
        {
            classes = new[] { new { classIndex = "ranger", subclassIndex = subclass, level } },
            baseAbilities = new { str = 12, dex = 16, con = 14, @int = 10, wis = 14, cha = 8 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
