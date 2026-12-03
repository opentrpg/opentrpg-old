using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackReimportTests
{
    private static JsonObject NoticePack(string id, string version, bool changed = false, bool spark = true, string race = "nebulino", object[]? renames = null)
    {
        var text = changed ? "Texto nuevo." : "Texto de ejemplo.";
        var pack = Pack(id, version, spells: spark ? [Spell(id, "chispa", "Chispa", text), Spell(id, "rocio", "Rocío")] : [Spell(id, "rocio", "Rocío")], renames: renames);
        pack["items"] = JsonSerializer.SerializeToNode(new[] { new { index = $"{id}-farol", name = "Farol de niebla", category = "AdventuringGear", costCp = changed ? 150 : 100, weightLb = 1 } });
        pack["races"] = JsonSerializer.SerializeToNode(new[] { new { index = $"{id}-{race}", name = "Nebulino", speed = changed ? 25 : 30, size = "Medium" } });
        pack["classes"] = JsonSerializer.SerializeToNode(new[]
        {
            new
            {
                index = $"{id}-guardian",
                name = "Guardián de niebla",
                hitDie = 8,
                multiclassing = new { },
                features = new[] { new { index = $"{id}-vigilia", name = "Vigilia", level = 1, description = new[] { text } } },
                levels = Enumerable.Range(1, 20).Select(l => new { level = l }).ToArray(),
            },
        });
        return pack;
    }

    private static async Task<CharacterDetailDto> NoticeHeroAsync(CampaignScenario s, string id)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Bruma");
        var url = ItemTestHelpers.Dnd5eCharacterUrl(hero.Id);
        var patch = await s.Dm.Client.PatchAsJsonAsync($"{url}/sheet", new
        {
            raceIndex = $"{id}-nebulino",
            classes = new[] { new { classIndex = $"{id}-guardian", level = 1 } },
            baseAbilities = new { str = 14, dex = 14, con = 13, @int = 10, wis = 10, cha = 8 },
            spells = new[] { new { spellIndex = $"{id}-chispa", classIndex = $"{id}-guardian", isPrepared = true } },
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        var items = await s.Dm.Client.GetFromJsonAsync<PagedResult<ItemSummaryDto>>("/api/v1/systems/dnd5e/catalog/items?search=farol%20de%20niebla&pageSize=100");
        var item = Assert.Single(items!.Items, i => i.Source == id);
        var added = await s.Dm.Client.PostAsJsonAsync($"/api/v1/characters/{hero.Id}/inventory", new { templateId = item.Id, quantity = 1 });
        Assert.Equal(HttpStatusCode.Created, added.StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static List<InvalidChoiceDto> Notices(CharacterDetailDto character) =>
        [.. character.InvalidChoices.Where(i => i.Kind == "content").OrderBy(i => i.SetId, StringComparer.Ordinal)];

    private static Task<HttpResponseMessage> AcknowledgeAsync(SignedInUser user, Guid characterId, string type, string index) =>
        user.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(characterId)}/content-notices/acknowledge", new { type, index });
}
