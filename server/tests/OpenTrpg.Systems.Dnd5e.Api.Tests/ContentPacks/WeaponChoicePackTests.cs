using System.Net;
using System.Text;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class WeaponChoicePackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public class WeaponChoicePackTests(WeaponChoicePackApiFactory factory) : IClassFixture<WeaponChoicePackApiFactory>
{
    private const string Feat = "example-weapon-feats-training";

    private const string Pack = $$"""
        {"formatVersion":1,"id":"example-weapon-feats","name":"Example weapon feats","version":"1.0.0",
         "feats":[{"index":"{{Feat}}","name":"Example weapon training","description":["Example text."],
           "choices":[{"key":"weapons","name":"Weapons","kind":"Weapon","choose":4}]}]}
        """;

    [Fact]
    public async Task A_weapon_proficiency_choice_offers_weapon_types_and_never_magic_items()
    {
        var admin = await factory.CreateAdminClientAsync();
        var import = await admin.PostAsync("/api/v1/admin/content-packs?confirm=true", new StringContent(Pack, Encoding.UTF8, "application/json"));
        Assert.True(import.StatusCode is HttpStatusCode.Created or HttpStatusCode.OK, await import.Content.ReadAsStringAsync());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var fighter = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, new { str = 15, dex = 12, con = 14, @int = 10, wis = 10, cha = 8 }, "champion");
        await ContentPackCreationTests.GrantAsync(s, fighter.Id);

        var plan = await ContentPackCreationTests.PlanAsync(s.Player, fighter.Id, "fighter");

        var weapons = plan.Choices.Single(c => c.Key == $"{Feat}/weapons").Options.Select(o => o.Index).ToList();
        Assert.Contains("longsword", weapons);
        Assert.Contains("dagger", weapons);
        Assert.DoesNotContain("dagger-of-venom", weapons);
        Assert.DoesNotContain("dancing-sword", weapons);
        Assert.DoesNotContain("defender", weapons);
    }
}
