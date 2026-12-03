using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ItemEnhancementsPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ItemEnhancementsPackTests(ItemEnhancementsPackApiFactory factory) : IClassFixture<ItemEnhancementsPackApiFactory>
{
    [Fact]
    public async Task A_player_with_the_feature_enhances_one_item_within_its_limits_and_the_sheet_explains_it()
    {
        var s = await ScenarioAsync();
        var (hero, sword, shield) = await FighterAsync(s, Subclass, 3);
        var feature = hero.System().ItemEnhancementFeature!;
        Assert.Equal(("forja-ejemplo-mano-experta", 1), (feature.FeatureIndex, feature.MaxPerItem));
        Assert.Equal([Sharp, Burning, Reinforced], feature.Options.Select(o => o.Index).Order(StringComparer.Ordinal));
        Assert.False(feature.Options.Single(o => o.Index == Burning).Available);
        var before = hero.Combat.Attacks.Single(a => a.ItemId == sword);

        var sharp = await EnhanceOkAsync(s.Player.Client, hero.Id, sword, Sharp);
        var attack = sharp.Combat.Attacks.Single(a => a.ItemId == sword);
        Assert.Equal(before.AttackBonus + 1, attack.AttackBonus);
        Assert.Contains(attack.AttackBreakdown!.Parts, p => p.Label == "Afilado (Longsword)" && p.Value == 1);
        Assert.StartsWith("1d10", attack.Damage, StringComparison.Ordinal);
        Assert.Contains("finesse", attack.Properties);
        var enhanced = Assert.Single(sharp.System().ItemEnhancements);
        Assert.Equal((sword, "1d10", "Afilado"), (enhanced.ItemId, enhanced.DamageDice, enhanced.Options.Single().Name));
        Assert.Equal(1, enhanced.Breakdowns["attack"].Total);

        Assert.Equal(HttpStatusCode.BadRequest, (await EnhanceAsync(s.Player.Client, hero.Id, sword, Sharp, Burning)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await EnhanceAsync(s.Player.Client, hero.Id, shield, Sharp)).StatusCode);

        var armorClass = sharp.Sheet.ArmorClass;
        var reinforced = await EnhanceOkAsync(s.Player.Client, hero.Id, shield, Reinforced);
        Assert.Equal(armorClass + 1, reinforced.Sheet.ArmorClass);
        Assert.Contains(reinforced.Sheet.Breakdowns["armorClass"].Parts, p => p.Label == "Reforzado (Shield)" && p.Value == 1);
        Assert.Contains(reinforced.Sheet.Breakdowns["save.con"].Parts, p => p.Label == "Reforzado (Shield)" && p.Value == 1);
        Assert.Contains("forja-ejemplo-liviano", reinforced.System().ItemEnhancements.Single(e => e.ItemId == shield).Properties);

        var patch = await s.Dm.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new { classes = new[] { new { classIndex = "fighter", subclassIndex = Subclass, level = 5 } } });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.BadRequest, (await EnhanceAsync(s.Player.Client, hero.Id, sword, Burning)).StatusCode);
        var burning = await EnhanceOkAsync(s.Player.Client, hero.Id, sword, Sharp, Burning);
        var fiery = burning.Combat.Attacks.Single(a => a.ItemId == sword);
        Assert.Equal("fire", fiery.DamageType);
        Assert.Contains(fiery.DamageBreakdown!.Parts, p => p.Label == "Ardiente (Longsword)" && p.Value == 1);

        var cleared = await EnhanceOkAsync(s.Player.Client, hero.Id, sword);
        Assert.DoesNotContain(cleared.System().ItemEnhancements, e => e.ItemId == sword);
    }

    [Fact]
    public async Task Without_the_feature_the_enhancement_is_a_request_the_dm_approves()
    {
        var s = await ScenarioAsync();
        var (hero, sword, _) = await FighterAsync(s, null, 3);
        Assert.Null(hero.System().ItemEnhancementFeature);

        var asked = await EnhanceAsync(s.Player.Client, hero.Id, sword, Sharp);
        Assert.Equal(HttpStatusCode.Accepted, asked.StatusCode);
        var request = (await asked.Content.ReadFromJsonAsync<ChangeRequestDto>())!;
        Assert.Equal(("ItemEnhancement", "Longsword"), (request.Type, request.Payload.GetProperty("itemName").GetString()));
        Assert.Empty((await s.Player.GetCharacterAsync(hero.Id)).System().ItemEnhancements);

        await s.Dm.ApproveAsync(request.Id);
        Assert.Equal(Sharp, Assert.Single((await s.Player.GetCharacterAsync(hero.Id)).System().ItemEnhancements).Options.Single().Index);

        Assert.Equal(HttpStatusCode.OK, (await EnhanceAsync(s.Dm.Client, hero.Id, sword)).StatusCode);
        Assert.Equal(HttpStatusCode.BadRequest, (await EnhanceAsync(s.Dm.Client, hero.Id, sword, "forja-ejemplo-nada")).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await EnhanceAsync(s.Dm.Client, hero.Id, Guid.NewGuid(), Sharp)).StatusCode);
    }

    [Fact]
    public async Task Only_one_graft_is_equipped_per_body_slot()
    {
        var s = await ScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Injertada");
        var iron = await s.Player.AddItemAsync(hero.Id, new { templateId = await ItemIdAsync(s, "Brazo de hierro"), quantity = 1 });
        var copper = await s.Player.AddItemAsync(hero.Id, new { templateId = await ItemIdAsync(s, "Brazo de cobre"), quantity = 1 });

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, iron.Id, new { equipped = true })).StatusCode);
        var second = await s.Player.PatchItemAsync(hero.Id, copper.Id, new { equipped = true });
        Assert.NotEqual(HttpStatusCode.OK, second.StatusCode);
        Assert.Contains("brazos", await second.Content.ReadAsStringAsync());

        var detail = await s.Player.GetCharacterAsync(hero.Id);
        Assert.Equal([("Brazo de hierro", "brazos", true), ("Brazo de cobre", "brazos", false)],
            detail.System().Grafts.Select(g => (g.Name, g.Slot, g.Equipped)).OrderByDescending(g => g.Equipped));

        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, iron.Id, new { equipped = false })).StatusCode);
        Assert.Equal(HttpStatusCode.OK, (await s.Player.PatchItemAsync(hero.Id, copper.Id, new { equipped = true })).StatusCode);
    }

    [Theory]
    [InlineData("feature", "{\"maxPerItemByLevel\":{\"3\":1}}", "itemEnhancement.optionSets")]
    [InlineData("feature", "{\"optionSets\":[\"forja-malo-ninguno\"],\"maxPerItemByLevel\":{\"3\":1}}", "itemEnhancement.optionSets[0]")]
    [InlineData("feature", "{\"optionSets\":[\"forja-malo-mejoras\"],\"maxPerItemByLevel\":{\"0\":1}}", "itemEnhancement.maxPerItemByLevel.0")]
    [InlineData("feature", "{\"optionSets\":[\"forja-malo-mejoras\"]}", "itemEnhancement.maxPerItemByLevel")]
    [InlineData("option", "{\"appliesTo\":[\"ring\"]}", "itemEffects.appliesTo[0]")]
    [InlineData("option", "{\"damageType\":\"tedio\"}", "itemEffects.damageType")]
    [InlineData("option", "{\"damageStep\":9}", "itemEffects.damageStep")]
    [InlineData("item", "{\"slot\":\" \"}", "graft.slot")]
    public async Task Invalid_enhancements_and_grafts_are_reported_with_their_path(string where, string json, string path)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = JsonNode.Parse(Pack().ToJsonString().Replace(Id, "forja-malo", StringComparison.Ordinal))!;
        var value = JsonNode.Parse(json)!;
        var prefix = where switch
        {
            "feature" => "classes[0].subclasses[0].levels[0].features[0]",
            "option" => "optionSets[0].options[0]",
            _ => "items[0]",
        };
        switch (where)
        {
            case "feature":
                pack["classes"]![0]!["subclasses"]![0]!["levels"]![0]!["features"]![0]!["itemEnhancement"] = value;
                break;
            case "option":
                pack["optionSets"]![0]!["options"]![0]!["itemEffects"] = value;
                break;
            default:
                pack["items"]![0]!["graft"] = value;
                break;
        }

        var response = await admin.PostAsync(PacksUrl, new StringContent(pack.ToJsonString(), Encoding.UTF8, "application/json"));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        Assert.True(body.Contains($"{prefix}.{path}", StringComparison.Ordinal), body);
    }
}
