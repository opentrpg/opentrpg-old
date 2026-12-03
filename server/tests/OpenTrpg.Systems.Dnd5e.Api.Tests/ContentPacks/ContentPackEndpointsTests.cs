using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ContentPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ContentPackEndpointsTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    [Fact]
    public async Task Importing_the_example_adds_its_subclass_item_spell_race_and_background()
    {
        var admin = await factory.CreateAdminClientAsync();

        var result = await ImportAsync(admin, Example(ExampleId));

        Assert.Equal(ExampleId, result.Id);
        Assert.Equal("Reinos de Ejemplo", result.Name);
        Assert.Equal("1.0.0", result.Version);
        Assert.Equal(1, result.Counts["subclasses"]);
        Assert.Equal(1, result.Counts["features"]);
        Assert.Equal(1, result.Counts["items"]);
        Assert.Equal(1, result.Counts["spells"]);
        Assert.Equal(1, result.Counts["races"]);
        Assert.Equal(1, result.Counts["subraces"]);
        Assert.Equal(2, result.Counts["traits"]);
        Assert.Equal(1, result.Counts["backgrounds"]);

        var fighter = await GetAsync<ClassDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/classes/fighter");
        var sentinel = Assert.Single(fighter.Subclasses, s => s.Index == "reinos-ejemplo-centinela");
        Assert.Equal(ExampleId, sentinel.Source);
        Assert.Equal("Centinela", sentinel.Name);
        Assert.Equal("Arquetipo marcial", sentinel.Flavor);
        var level3 = Assert.Single(sentinel.Levels);
        Assert.Equal(3, level3.Level);
        Assert.Equal("Vigilia", Assert.Single(level3.Features).Name);
        Assert.Equal("srd", Assert.Single(fighter.Subclasses, s => s.Index == "champion").Source);

        var items = await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20alba");
        var sword = Assert.Single(items.Items);
        Assert.Equal(ExampleId, sword.Source);
        Assert.Equal("Rare", sword.Rarity);
        var swordDetail = await GetAsync<ItemDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/items/{sword.Id}");
        Assert.Equal(["AttackBonus", "DamageBonus"], swordDetail.Modifiers.Select(m => m.Kind));
        Assert.Equal("1d10", swordDetail.VersatileDice);

        var spells = await GetAsync<PagedResult<SpellSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/spells?search=luz%20del%20alba");
        var spell = Assert.Single(spells.Items);
        Assert.Equal(ExampleId, spell.Source);
        Assert.Equal("Evocation", spell.School);
        Assert.Equal("Damage", spell.Category);
        var spellDetail = await GetAsync<SpellDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/spells/{spell.Index}");
        Assert.Equal("2d8", spellDetail.Damage?.AtSlotLevel?[1]);
        Assert.Equal("dex", spellDetail.DcAbility);
        Assert.Contains((await GetAsync<PagedResult<SpellSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/spells?classIndex=paladin&level=1&pageSize=100")).Items, x => x.Index == spell.Index);

        var races = await GetAsync<List<RaceSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/races");
        Assert.Equal(ExampleId, Assert.Single(races, r => r.Index == "reinos-ejemplo-aurano").Source);
        Assert.All(races.Where(r => r.Index == "elf"), r => Assert.Equal("srd", r.Source));
        var race = await GetAsync<RaceDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/races/reinos-ejemplo-aurano");
        Assert.Equal("Brillo", Assert.Single(race.Traits).Name);
        var subrace = Assert.Single(race.Subraces);
        Assert.Equal("Mirada clara", Assert.Single(subrace.Traits).Name);
        Assert.Equal(new AbilityBonusDto("wis", 1), Assert.Single(subrace.AbilityBonuses));

        var backgrounds = await GetAsync<List<BackgroundDto>>(admin, "/api/v1/systems/dnd5e/catalog/backgrounds");
        var lighthouse = Assert.Single(backgrounds, b => b.Index == "reinos-ejemplo-farero");
        Assert.Equal(ExampleId, lighthouse.Source);
        Assert.Equal(["Perception", "Survival"], Assert.Single(lighthouse.Choices!.Skills).Fixed.Select(f => f.Name));

        var packs = await GetAsync<List<ContentPackDto>>(admin, PacksUrl);
        var pack = Assert.Single(packs, p => p.Id == ExampleId);
        Assert.Equal("Reinos de Ejemplo", pack.Name);
        Assert.Equal(2, pack.Counts["traits"]);

        var sources = await GetAsync<List<CatalogSourceDto>>(admin, "/api/v1/systems/dnd5e/catalog/sources");
        Assert.Equal("srd", sources[0].Id);
        Assert.Contains(new CatalogSourceDto(ExampleId, "Reinos de Ejemplo", "1.0.0"), sources);
    }

    [Fact]
    public async Task Reimporting_with_a_new_name_updates_the_item_and_keeps_its_id()
    {
        const string id = "reinos-ejemplo-re";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Example(id));
        var before = Assert.Single((await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20alba&pageSize=100")).Items, i => i.Source == id);

        var renamed = Example(id).Replace("Espada del Alba", "Espada del Ocaso", StringComparison.Ordinal).Replace("\"1.0.0\"", "\"1.1.0\"", StringComparison.Ordinal);
        var response = await admin.PostAsync(PacksUrl, new StringContent(renamed, Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);

        var after = Assert.Single((await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20ocaso&pageSize=100")).Items, i => i.Source == id);
        Assert.Equal(before.Id, after.Id);
        Assert.DoesNotContain((await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20alba&pageSize=100")).Items, i => i.Source == id);

        var pack = Assert.Single(await GetAsync<List<ContentPackDto>>(admin, PacksUrl), p => p.Id == id);
        Assert.Equal("1.1.0", pack.Version);

        Assert.Equal(HttpStatusCode.Created, (await admin.PostAsync(PacksUrl, new StringContent(renamed, Encoding.UTF8, "application/json"))).StatusCode);
        await factory.WithDbAsync(async db =>
        {
            Assert.Equal(1, await db.ContentPacks.CountAsync(x => x.Id == id));
            Assert.Equal(1, await db.Set<SubclassDefinition>().CountAsync(x => x.Source == id));
            Assert.Equal(1, await db.ItemTemplates.CountAsync(x => x.Source == id));
        });
    }

    [Fact]
    public async Task Deleting_a_pack_removes_its_content_and_characters_still_load_marked_as_missing()
    {
        const string id = "reinos-ejemplo-del";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Example(id));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var created = await s.Dm.Client.PostAsJsonAsync($"/api/v1/campaigns/{s.CampaignId}/characters", new { name = "Vigía", ownerUserId = (Guid?)null });
        Assert.Equal(HttpStatusCode.Created, created.StatusCode);
        var characterId = (await created.Content.ReadFromJsonAsync<CharacterDetailDto>())!.Id;

        var patch = await s.Dm.Client.PatchAsJsonAsync($"/api/v1/systems/dnd5e/characters/{characterId}/sheet", new
        {
            raceIndex = $"{id}-aurano",
            subraceIndex = $"{id}-aurano-del-alba",
            backgroundIndex = $"{id}-farero",
            classes = new[] { new { classIndex = "fighter", subclassIndex = $"{id}-centinela", level = 3 } },
            spells = new[] { new { spellIndex = $"{id}-luz-del-alba", classIndex = "fighter", isPrepared = true } },
        });
        Assert.Equal(HttpStatusCode.OK, patch.StatusCode);
        var withPack = (await patch.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        Assert.Equal("Centinela", withPack.Classes.Single().SubclassName);
        Assert.Equal("Aurano", withPack.RaceName);
        Assert.False(withPack.CatalogMissing);
        Assert.False(withPack.Classes.Single().CatalogMissing);

        var sword = Assert.Single((await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20alba&pageSize=100")).Items, i => i.Source == id);
        var added = await s.Dm.Client.PostAsJsonAsync($"/api/v1/characters/{characterId}/inventory", new { templateId = sword.Id, quantity = 1 });
        Assert.Equal(HttpStatusCode.Created, added.StatusCode);

        Assert.Equal(HttpStatusCode.NoContent, (await admin.DeleteAsync($"{PacksUrl}/{id}")).StatusCode);

        var fighter = await GetAsync<ClassDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/classes/fighter");
        Assert.DoesNotContain(fighter.Subclasses, x => x.Source == id);
        Assert.DoesNotContain((await GetAsync<PagedResult<ItemSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/items?search=espada%20del%20alba&pageSize=100")).Items, i => i.Source == id);
        Assert.DoesNotContain((await GetAsync<PagedResult<SpellSummaryDto>>(admin, "/api/v1/systems/dnd5e/catalog/spells?search=luz%20del%20alba&pageSize=100")).Items, x => x.Source == id);
        Assert.Equal(HttpStatusCode.NotFound, (await admin.GetAsync($"/api/v1/systems/dnd5e/catalog/races/{id}-aurano")).StatusCode);
        Assert.DoesNotContain(await GetAsync<List<ContentPackDto>>(admin, PacksUrl), p => p.Id == id);

        var detail = await GetAsync<CharacterDetailDto>(s.Dm.Client, $"/api/v1/characters/{characterId}");
        Assert.True(detail.CatalogMissing);
        Assert.True(detail.RaceCatalogMissing);
        Assert.True(detail.BackgroundCatalogMissing);
        var fighterClass = Assert.Single(detail.Classes);
        Assert.True(fighterClass.CatalogMissing);
        Assert.Equal($"{id}-centinela", fighterClass.SubclassIndex);
        Assert.Null(fighterClass.SubclassName);
        var spell = Assert.Single(detail.Spells);
        Assert.True(spell.CatalogMissing);
        Assert.Null(spell.SpellName);
        Assert.Null(detail.RaceName);
        Assert.Equal(sword.Id, Assert.Single(detail.Inventory.Items).TemplateId);
        Assert.True(detail.Sheet.HitPointsMax > 0);

        Assert.Equal(HttpStatusCode.NotFound, (await admin.DeleteAsync($"{PacksUrl}/{id}")).StatusCode);
    }
}
