using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Systems;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PackReimportTests(PackReimportApiFactory factory) : IClassFixture<PackReimportApiFactory>
{
    [Fact]
    public async Task A_first_import_lists_everything_as_added_and_affects_nobody()
    {
        const string id = "brumas-primera";
        var admin = await factory.CreateAdminClientAsync();

        var report = await DryRunAsync(admin, Pack(id, "1.0.0"));

        Assert.Equal((id, "1.0.0", (string?)null), (report.PackId, report.Version, report.PreviousVersion));
        Assert.Equal(
            [("feats", $"{id}-paso-sereno", "Paso sereno"), ("items", $"{id}-farol", "Farol de bruma"), ("spells", $"{id}-chispa", "Chispa"), ("spells", $"{id}-rocio", "Rocío")],
            report.Added.Select(a => (a.Type, a.Index, a.Name)));
        Assert.Empty(report.Changed);
        Assert.Empty(report.Removed);
        Assert.Empty(report.Renamed);
        Assert.Empty(report.Affected.Campaigns);
        Assert.DoesNotContain((await admin.GetFromJsonAsync<List<ContentPackDto>>(PacksUrl))!, p => p.Id == id);

        await ImportAsync(admin, Pack(id, "1.0.0"));
        var again = await DryRunAsync(admin, Pack(id, "1.0.1"));
        Assert.Equal("1.0.0", again.PreviousVersion);
        Assert.Empty(again.Added);
        Assert.Empty(again.Changed);
    }

    [Fact]
    public async Task The_report_lists_the_changes_and_the_characters_of_each_campaign_and_the_import_needs_confirmation()
    {
        const string id = "brumas-informe";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Pack(id, "1.0.0"));
        var first = await factory.CreateCampaignScenarioAsync();
        var second = await factory.CreateCampaignScenarioAsync();
        await first.EnablePacksAsync(id);
        await second.EnablePacksAsync(id);
        var heroOne = await HeroAsync(first, id, "paso-sereno", "chispa");
        var heroTwo = await HeroAsync(second, id, null, "rocio", lantern: true);

        var next = Pack(
            id,
            "2.0.0",
            feats: [Feat(id, "paso-sereno", "Paso sereno", "Texto nuevo."), Feat(id, "ojo-atento", "Ojo atento", "Texto de ejemplo.")],
            spells: [Spell(id, "rocio", "Rocío")]);
        next.Remove("items");
        var report = await DryRunAsync(admin, next);

        Assert.Equal(("2.0.0", "1.0.0"), (report.Version, report.PreviousVersion));
        Assert.Equal([("feats", $"{id}-ojo-atento")], report.Added.Select(a => (a.Type, a.Index)));
        Assert.Equal([("feats", $"{id}-paso-sereno")], report.Changed.Select(a => (a.Type, a.Index)));
        Assert.Equal([("items", $"{id}-farol"), ("spells", $"{id}-chispa")], report.Removed.Select(a => (a.Type, a.Index)));
        Assert.Equal(2, report.Affected.Campaigns.Count);
        var one = Assert.Single(Assert.Single(report.Affected.Campaigns, c => c.Id == first.CampaignId).Characters);
        Assert.Equal(heroOne.Id, one.Id);
        Assert.Equal(
            [new PackContentUse("feats", $"{id}-paso-sereno", "changed", "Paso sereno"), new PackContentUse("spells", $"{id}-chispa", "removed", "Chispa")],
            one.Uses);
        var two = Assert.Single(Assert.Single(report.Affected.Campaigns, c => c.Id == second.CampaignId).Characters);
        Assert.Equal((heroTwo.Id, "Vela"), (two.Id, two.Name));
        Assert.Equal([new PackContentUse("items", $"{id}-farol", "removed", "Farol de bruma")], two.Uses);
        Assert.Equal("1.0.0", Assert.Single((await admin.GetFromJsonAsync<List<ContentPackDto>>(PacksUrl))!, p => p.Id == id).Version);

        var refused = await PostAsync(admin, next);
        Assert.Equal(HttpStatusCode.Conflict, refused.StatusCode);
        using (var problem = JsonDocument.Parse(await refused.Content.ReadAsStringAsync()))
        {
            Assert.Equal("import-affects-characters", problem.RootElement.GetProperty("code").GetString());
            Assert.Equal(2, problem.RootElement.GetProperty("report").GetProperty("affected").GetProperty("campaigns").GetArrayLength());
        }

        await ImportAsync(admin, next, confirm: true);
        Assert.Equal("2.0.0", Assert.Single((await admin.GetFromJsonAsync<List<ContentPackDto>>(PacksUrl))!, p => p.Id == id).Version);
        var after = await first.Player.GetCharacterAsync(heroOne.Id);
        Assert.False(Assert.Single(after.Spells).CatalogMissing);
        Assert.Equal(
            [($"{id}-paso-sereno", "content-changed"), ($"{id}-chispa", "content-removed")],
            after.InvalidChoices.Select(i => (i.Item.Index, i.Code)));
        Assert.Contains("changed", after.InvalidChoices[0].Reason, StringComparison.Ordinal);
        var item = Assert.Single((await second.Player.GetCharacterAsync(heroTwo.Id)).InvalidChoices);
        Assert.Equal(("content", "items", $"{id}-farol", "Farol de bruma", "content-removed"), (item.Kind, item.SetId, item.Item.Index, item.Item.Name, item.Code));
    }

    [Fact]
    public async Task Removed_content_marks_the_choice_and_content_changed_back_clears_it()
    {
        const string id = "brumas-quitado";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Pack(id, "1.0.0"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await HeroAsync(s, id, "paso-sereno", null);

        await ImportAsync(admin, Pack(id, "1.1.0", feats: [Feat(id, "paso-sereno", "Paso sereno", "Texto nuevo.")]), confirm: true);
        Assert.Equal("content-changed", Assert.Single((await s.Player.GetCharacterAsync(hero.Id)).InvalidChoices).Code);

        await ImportAsync(admin, Pack(id, "1.2.0"), confirm: true);
        Assert.Empty((await s.Player.GetCharacterAsync(hero.Id)).InvalidChoices);

        await ImportAsync(admin, Pack(id, "2.0.0", feats: [Feat(id, "ojo-atento", "Ojo atento", "Texto de ejemplo.")]), confirm: true);
        var invalid = Assert.Single((await s.Player.GetCharacterAsync(hero.Id)).InvalidChoices);
        Assert.Equal(($"{id}-paso-sereno", "content-removed"), (invalid.Item.Index, invalid.Code));
        Assert.Contains("removed", invalid.Reason, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Renames_move_a_characters_feat_and_spell_to_the_new_index()
    {
        const string id = "brumas-nombres";
        var admin = await factory.CreateAdminClientAsync();
        await ImportAsync(admin, Pack(id, "1.0.0"));
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(id);
        var hero = await HeroAsync(s, id, "paso-sereno", "chispa");

        var next = Pack(
            id,
            "2.0.0",
            feats: [Feat(id, "paso-calmo", "Paso sereno", "Texto de ejemplo.")],
            spells: [Spell(id, "centella", "Chispa"), Spell(id, "rocio", "Rocío")],
            renames: [new { type = "feats", from = $"{id}-paso-sereno", to = $"{id}-paso-calmo" }, new { type = "spells", from = $"{id}-chispa", to = $"{id}-centella" }]);
        var report = await DryRunAsync(admin, next);
        Assert.Equal([new PackRenameRef("feats", $"{id}-paso-sereno", $"{id}-paso-calmo"), new PackRenameRef("spells", $"{id}-chispa", $"{id}-centella")], report.Renamed);
        Assert.Empty(report.Added);
        Assert.Empty(report.Removed);
        var uses = Assert.Single(Assert.Single(report.Affected.Campaigns).Characters).Uses;
        Assert.All(uses, u => Assert.Equal("renamed", u.Change));

        Assert.Equal(HttpStatusCode.Conflict, (await PostAsync(admin, next)).StatusCode);
        await ImportAsync(admin, next, confirm: true);

        var after = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal($"{id}-paso-calmo", Assert.Single(after.Feats).Index);
        var spell = Assert.Single(after.Spells);
        Assert.Equal(($"{id}-centella", false), (spell.SpellIndex, spell.CatalogMissing));
        Assert.Empty(after.InvalidChoices);
    }

    [Fact]
    public async Task Bad_renames_are_rejected_with_their_paths()
    {
        const string id = "brumas-errores";
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack(id, "1.0.0", renames:
        [
            new { type = "wands", from = $"{id}-vara", to = $"{id}-vara-nueva" },
            new { type = "feats", from = $"{id}-paso-sereno", to = $"{id}-paso-sereno" },
            new { type = "spells", from = $"{id}-brasa", to = $"{id}-hielo" },
            new { type = "spells", from = $"{id}-viejo", to = $"{id}-chispa" },
            new { type = "spells", from = $"{id}-viejo", to = $"{id}-rocio" },
        ]);

        var errors = await ErrorsAsync(await PostAsync(admin, pack, "?dryRun=true"));

        Assert.Contains(errors, e => e.StartsWith("renames[0].type:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("renames[1].from:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("renames[2].to:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("renames[4].from:", StringComparison.Ordinal));
        Assert.DoesNotContain(errors, e => e.StartsWith("renames[3]", StringComparison.Ordinal));
        Assert.Equal(4, errors.Count(e => e.StartsWith("renames[", StringComparison.Ordinal)));
        Assert.Equal(errors, await ErrorsAsync(await PostAsync(admin, pack)));
    }
}
