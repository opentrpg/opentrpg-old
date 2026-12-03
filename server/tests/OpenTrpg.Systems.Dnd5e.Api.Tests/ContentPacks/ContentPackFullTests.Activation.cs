using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackFullTests
{
    [Fact]
    public async Task Packs_are_seen_only_where_a_dm_enables_them_and_disabling_one_keeps_the_sheet()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportExampleAsync(admin);
        var s = await factory.CreateCampaignScenarioAsync();
        var scoped = $"?campaignId={s.CampaignId}";

        var packs = await GetAsync<List<CampaignContentPackDto>>(s.Player.Client, $"{s.Url}/content-packs");
        Assert.Contains(packs, p => p is { Id: "srd", IsBase: true, Enabled: true });
        Assert.Contains(packs, p => p is { Id: PackId, IsBase: false, Enabled: false });
        Assert.DoesNotContain(await GetAsync<List<ClassSummaryDto>>(s.Player.Client, $"{CatalogUrl}/classes{scoped}"), c => c.Index == Weaver);
        Assert.Contains(await GetAsync<List<ClassSummaryDto>>(s.Player.Client, $"{CatalogUrl}/classes"), c => c.Index == Weaver);
        var sources = await GetAsync<List<CatalogSourceDto>>(s.Player.Client, $"{CatalogUrl}/sources{scoped}");
        Assert.Equal(("srd", true, true), (sources[0].Id, sources[0].IsBase, sources[0].Enabled));
        Assert.Contains(sources, x => x.Id == PackId && x.Enabled == false);
        Assert.Equal(HttpStatusCode.NotFound, (await s.Outsider.Client.GetAsync($"{CatalogUrl}/classes{scoped}")).StatusCode);

        var draft = await s.Player.CreateCharacterAsync(s.CampaignId, "Sin paquete");
        var refused = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(draft.Id)}/sheet", new { classes = new[] { new { classIndex = Weaver, level = 1 } } });
        Assert.Equal(HttpStatusCode.BadRequest, refused.StatusCode);
        Assert.Contains("content pack that is disabled", await refused.Content.ReadAsStringAsync(), StringComparison.Ordinal);

        Assert.Equal(HttpStatusCode.Forbidden, (await s.Player.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = new[] { PackId } })).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = new[] { "no-such-pack" } })).StatusCode);
        await s.EnablePacksAsync(PackId);
        Assert.Contains(await GetAsync<List<ClassSummaryDto>>(s.Player.Client, $"{CatalogUrl}/classes{scoped}"), c => c.Index == Weaver);
        Assert.Contains(await GetAsync<List<CatalogSourceDto>>(s.Player.Client, $"{CatalogUrl}/sources{scoped}"), x => x.Id == PackId && x.Enabled == true);

        var weaver = await DraftAsync(s, Weaver, level: 1, intelligence: 15);
        var fighter = await DraftAsync(s, "fighter", level: 3, intelligence: 10, subclass: "champion");
        await GrantAsync(s, fighter.Id);
        var plan = await PlanAsync(s.Player, fighter.Id);
        var asi = Assert.Single(plan.Choices, c => c.Kind == "AsiOrFeat");
        Assert.Contains(asi.Options, o => o.Index == Feat && o.Eligible);
        fighter = await ApplyAsync(s.Player, fighter.Id, new { classIndex = "fighter", hitPointsRolled = 5, choices = new object[] { new { key = "asi", selected = new { feat = Feat } } } });
        Assert.Empty(fighter.InvalidChoices);

        await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = Array.Empty<string>() });
        var weaverAfter = await s.Player.GetCharacterAsync(weaver.Id);
        Assert.Equal(("Echo Weaver", false), (weaverAfter.Classes.Single().ClassName, weaverAfter.CatalogMissing));
        Assert.Equal(2, weaverAfter.Resources.Single(r => r.Key == Echoes).Max);
        var fighterAfter = await s.Player.GetCharacterAsync(fighter.Id);
        var invalid = Assert.Single(fighterAfter.InvalidChoices);
        Assert.Equal((Feat, "pack-disabled"), (invalid.Item.Index, invalid.Code));
        Assert.Contains("disabled in the campaign", invalid.Reason, StringComparison.Ordinal);
        Assert.DoesNotContain(await GetAsync<List<ClassSummaryDto>>(s.Player.Client, $"{CatalogUrl}/classes{scoped}"), c => c.Index == Weaver);

        var keep = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(weaver.Id)}/sheet", new { classes = new[] { new { classIndex = Weaver, level = 1 } } });
        Assert.Equal(HttpStatusCode.OK, keep.StatusCode);
        await GrantAsync(s, weaver.Id);
        var next = await PlanAsync(s.Player, weaver.Id);
        Assert.Equal((Weaver, 2), (next.ClassIndex, next.ClassLevel));
        Assert.Contains(next.Classes, c => c.ClassIndex == Weaver);
        Assert.DoesNotContain(next.Classes, c => c.ClassIndex != Weaver && c.ClassIndex.StartsWith("sample-echoes-", StringComparison.Ordinal));
    }

    [Fact]
    public async Task A_pack_can_require_another_one_whose_content_it_extends()
    {
        var admin = await factory.CreateAdminClientAsync();
        await ImportExampleAsync(admin);

        JsonObject Extra(string id, params string[] requires) => JsonSerializer.SerializeToNode(new
        {
            formatVersion = 1,
            id,
            name = $"Extra {id}",
            version = "1.0.0",
            requires,
            classes = new[]
            {
                new
                {
                    extends = Weaver,
                    subclasses = new[] { new { index = $"{id}-dusk-choir", name = "Dusk Choir", levels = Array.Empty<object>() } },
                },
            },
        })!.AsObject();

        var orphan = await ImportErrorsAsync(admin, Extra("echoes-orphan"));
        Assert.Contains(orphan, e => e.StartsWith("classes[0].extends:", StringComparison.Ordinal));
        var unknown = await ImportErrorsAsync(admin, Extra("echoes-unknown", "not-imported"));
        Assert.Contains(unknown, e => e.StartsWith("requires[0]:", StringComparison.Ordinal));

        var created = await admin.PostAsync(PacksUrl, Json(Extra("echoes-dusk", PackId)));
        Assert.True(created.StatusCode == HttpStatusCode.Created, await created.Content.ReadAsStringAsync());
        var result = (await created.Content.ReadFromJsonAsync<ContentPackImportResultDto>())!;
        Assert.Equal([PackId], result.Requires);
        Assert.Contains(await GetAsync<List<ContentPackDto>>(admin, PacksUrl), p => p.Id == "echoes-dusk" && p.Requires.SequenceEqual(new[] { PackId }));
        var weaver = await GetAsync<ClassDetailDto>(admin, $"{CatalogUrl}/classes/{Weaver}");
        Assert.Contains(weaver.Subclasses, x => x.Index == "echoes-dusk-dusk-choir" && x.Source == "echoes-dusk");

        var s = await factory.CreateCampaignScenarioAsync();
        var missing = await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = new[] { "echoes-dusk" } });
        Assert.Equal(HttpStatusCode.BadRequest, missing.StatusCode);
        Assert.Contains("missing-requirement", await missing.Content.ReadAsStringAsync(), StringComparison.Ordinal);
        var both = await s.Dm.Client.PutAsJsonAsync($"{s.Url}/content-packs", new { packIds = new[] { "echoes-dusk", PackId } });
        Assert.Equal(HttpStatusCode.OK, both.StatusCode);
        var classes = await GetAsync<ClassDetailDto>(s.Player.Client, $"{CatalogUrl}/classes/{Weaver}?campaignId={s.CampaignId}");
        Assert.Equal(2, classes.Subclasses.Count);

        var required = await admin.DeleteAsync($"{PacksUrl}/{PackId}");
        Assert.Equal(HttpStatusCode.Conflict, required.StatusCode);
        Assert.Contains("echoes-dusk", await required.Content.ReadAsStringAsync(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task Invalid_pack_classes_items_and_creatures_are_reported_with_their_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Example())!.AsObject();
        pack["id"] = "bad-echoes";
        var json = pack.ToJsonString().Replace("sample-echoes-", "bad-echoes-", StringComparison.Ordinal);
        pack = JsonNode.Parse(json)!.AsObject();
        var weaver = pack["classes"]![0]!.AsObject();
        var plain = weaver.DeepClone().AsObject();
        plain["index"] = "bad-echoes-plain";
        plain.Remove("multiclassing");
        plain.Remove("subclasses");
        pack["classes"]!.AsArray().Add(plain);
        weaver["multiclassing"]!["proficiencies"]!.AsObject().Remove("skillsFrom");
        weaver["levels"]!.AsArray().RemoveAt(19);
        weaver["hitDie"] = 7;
        weaver["spellcasting"]!["slots"] = null;
        weaver["resources"]![0]!["max"] = "classSpecific:none";
        weaver["subclassFlavor"] = new string('x', 500);
        pack["items"]![0]!["firearm"]!["misfire"] = 0;
        pack["items"]![1]!["weapon"] = JsonNode.Parse("""{ "category": "legendary", "range": "melee", "damage": "1d4", "damageType": "piercing" }""");
        pack["creatures"]![0]!["challengeRating"] = 40;
        pack["creatures"]![0]!["abilities"]!["luck"] = 3;
        pack["reference"]!["languages"]![0]!["index"] = "unprefixed-tongue";

        var errors = await ImportErrorsAsync(admin, pack);
        var all = string.Join("\n", errors);

        Assert.Contains(errors, e => e.StartsWith("classes[0].levels: Missing levels: 20", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].hitDie:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].spellcasting.slots:", StringComparison.Ordinal));
        Assert.Contains("classes[0].multiclassing.proficiencies.skillsFrom: Required field.", errors);
        Assert.Contains("classes[1].multiclassing: Required field.", errors);
        Assert.Contains(errors, e => e.StartsWith("classes[0].resources[0].max:", StringComparison.Ordinal));
        Assert.True(errors.Any(e => e.StartsWith("classes[0].subclassFlavor:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("items[0].firearm.misfire:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("items[1].weapon.category:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("creatures[0].challengeRating:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("creatures[0].abilities.luck:", StringComparison.Ordinal)), all);
        Assert.True(errors.Any(e => e.StartsWith("reference.languages[0].index:", StringComparison.Ordinal)), all);

        var extension = JsonSerializer.SerializeToNode(new
        {
            formatVersion = 1,
            id = "echoes-bad-extension",
            name = "Bad extension",
            version = "1",
            classes = new object[] { new { extends = "wizard", hitDie = 6, levels = Array.Empty<object>() } },
        })!;
        var extensionErrors = await ImportErrorsAsync(admin, extension);
        Assert.Contains(extensionErrors, e => e.StartsWith("classes[0].hitDie:", StringComparison.Ordinal));
        Assert.Contains(extensionErrors, e => e.StartsWith("classes[0].levels:", StringComparison.Ordinal));

        var otherSystem = await ImportErrorsAsync(admin, JsonSerializer.SerializeToNode(new { formatVersion = 1, system = "other-system", id = "echoes-other", name = "Other", version = "1" })!);
        Assert.Contains(otherSystem, e => e.StartsWith("system:", StringComparison.Ordinal));
    }
}
