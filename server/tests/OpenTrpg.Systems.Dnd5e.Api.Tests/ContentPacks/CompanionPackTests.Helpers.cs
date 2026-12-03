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

    private const string Subclass = "compas-ejemplo-hechizo";

    private static readonly object Companion = new
    {
        creatures = new { filter = new { types = new[] { "beast" }, maxChallengeRating = 0.25, sizes = new[] { "Medium", "Small" } } },
        stats = new
        {
            hitPoints = "self:hp+2*owner:classLevel",
            armorClass = "self:ac+owner:prof",
            attackBonus = "owner:spellAttack",
            damageBonus = "owner:prof",
            saves = "owner:prof",
        },
    };

    private static object Pack(object companion) => new
    {
        formatVersion = 1,
        id = "compas-ejemplo",
        name = "Compañeros de Ejemplo",
        version = "1.0.0",
        classes = new[]
        {
            new
            {
                extends = "wizard",
                subclasses = new[]
                {
                    new
                    {
                        index = Subclass,
                        name = "Hechizo de ejemplo",
                        flavor = "Tradición arcana",
                        description = new[] { "Texto de ejemplo." },
                        levels = new[]
                        {
                            new
                            {
                                level = 2,
                                features = new[]
                                {
                                    new { index = "compas-ejemplo-familiar", name = "Familiar de ejemplo", description = new[] { "Texto de ejemplo: un familiar te acompaña." }, companion },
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

    private static async Task<Guid> ActiveWizardWithWolfAsync(CampaignScenario s)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Hechicera");
        await PatchAsync(s, hero.Id, level: 2, subclass: Subclass, client: s.Player.Client);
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
            classes = new[] { new { classIndex = "wizard", subclassIndex = subclass, level } },
            baseAbilities = new { str = 8, dex = 14, con = 14, @int = 16, wis = 12, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        return (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
    }
}
