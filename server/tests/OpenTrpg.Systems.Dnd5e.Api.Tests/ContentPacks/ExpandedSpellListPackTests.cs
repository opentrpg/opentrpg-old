using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class ExpandedSpellListPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class ExpandedSpellListPackTests(ExpandedSpellListPackApiFactory factory) : IClassFixture<ExpandedSpellListPackApiFactory>
{
    [Fact]
    public async Task A_warlock_with_the_patron_may_learn_the_expanded_spells_and_one_without_it_may_not()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var withPatron = await LevelOneAsync(s, "warlock", Patron, "Brujo del bosque");
        var plan = await PlanAsync(s.Player, withPatron.Id);
        var spells = Assert.Single(plan.Choices, c => c.Kind == "SpellsKnown");
        Assert.True(spells.Options.Single(o => o.Index == "faerie-fire").Eligible);
        Assert.True(spells.Options.Single(o => o.Index == "sleep").Eligible);
        Assert.Contains(spells.Options, o => o.Index == "hellish-rebuke");
        Assert.DoesNotContain(spells.Options, o => o.Index == "magic-missile");

        var detail = await s.Player.GetCharacterAsync(withPatron.Id);
        Assert.DoesNotContain(detail.Spells, sp => sp.SpellIndex is "faerie-fire" or "sleep");

        var learned = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(withPatron.Id)}/level-up", new
        {
            hitPointsRolled = 5,
            choices = new object[]
            {
                new { key = "eldritch-invocations", selected = new[] { "eldritch-invocation-armor-of-shadows", "eldritch-invocation-beast-speech" } },
                new { key = "spells-known", selected = new[] { "faerie-fire" } },
            },
        });
        var body = await learned.Content.ReadAsStringAsync();
        Assert.True(learned.StatusCode == HttpStatusCode.OK, body);
        var after = JsonSerializer.Deserialize<CharacterDetailDto>(body, new JsonSerializerOptions(JsonSerializerDefaults.Web))!;
        Assert.Contains(after.Spells, sp => sp.SpellIndex == "faerie-fire" && sp.ClassIndex == "warlock" && !sp.AlwaysPrepared);
        Assert.DoesNotContain(after.Spells, sp => sp.SpellIndex == "sleep");

        var fiend = await LevelOneAsync(s, "warlock", "fiend", "Brujo infernal");
        var fiendSpells = Assert.Single((await PlanAsync(s.Player, fiend.Id)).Choices, c => c.Kind == "SpellsKnown");
        Assert.DoesNotContain(fiendSpells.Options, o => o.Index is "faerie-fire" or "sleep");
    }

    [Fact]
    public async Task A_cleric_with_the_domain_may_prepare_the_expanded_spells()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var withDomain = await LevelOneAsync(s, "cleric", Domain, "Clériga de ejemplo");
        var candidates = Assert.Single((await PreparationAsync(s.Player, withDomain.Id)).Classes).Candidates;
        Assert.Contains(candidates, sp => sp.Index == "magic-missile");
        Assert.Contains(candidates, sp => sp.Index == "bless");
        Assert.DoesNotContain(candidates, sp => sp.Index is "faerie-fire" or "sleep");

        var prepared = await s.Player.Client.PostAsJsonAsync(
            $"{ItemTestHelpers.Dnd5eCharacterUrl(withDomain.Id)}/spell-preparation",
            new { classes = new[] { new { classIndex = "cleric", spells = new[] { "magic-missile", "bless" } } } });
        Assert.True(prepared.StatusCode == HttpStatusCode.OK, await prepared.Content.ReadAsStringAsync());

        var plain = await LevelOneAsync(s, "cleric", null, "Clérigo sin dominio");
        var plainCandidates = Assert.Single((await PreparationAsync(s.Player, plain.Id)).Classes).Candidates;
        Assert.DoesNotContain(plainCandidates, sp => sp.Index == "magic-missile");
    }

    [Fact]
    public async Task The_catalog_labels_the_spells_of_an_expanded_list()
    {
        await ImportAsync();
        var admin = await factory.CreateAdminClientAsync();

        var detail = (await admin.GetFromJsonAsync<SpellDetailDto>("/api/v1/systems/dnd5e/catalog/spells/faerie-fire"))!;
        var expansion = Assert.Single(detail.ExpandedBy);
        Assert.Equal((Patron, PatronName, "warlock", "pactos-ejemplo"), (expansion.SubclassIndex, expansion.SubclassName, expansion.ClassIndex, expansion.Source));
        Assert.DoesNotContain("warlock", detail.ClassIndexes);

        var page = (await admin.GetFromJsonAsync<PagedResult<SpellSummaryDto>>("/api/v1/systems/dnd5e/catalog/spells?level=1&pageSize=200"))!;
        Assert.Equal([Patron], page.Items.Single(sp => sp.Index == "sleep").ExpandedBy.Select(e => e.SubclassIndex));
        Assert.Equal([Domain], page.Items.Single(sp => sp.Index == "magic-missile").ExpandedBy.Select(e => e.SubclassIndex));
        Assert.Empty(page.Items.Single(sp => sp.Index == "bless").ExpandedBy);
    }

    [Fact]
    public async Task Wrong_levels_unknown_and_repeated_spells_are_reported()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Pack();
        pack["id"] = "pactos-malos";
        pack["classes"]![0]!["subclasses"]![0]!["index"] = "pactos-malos-x";
        pack["classes"]![0]!["subclasses"]![0]!["expandedSpellList"] = JsonNode.Parse("""
            [
              {"index":"faerie-fire","level":2},
              {"index":"conjuro-inexistente","level":1},
              {"index":"sleep","level":1},
              {"index":"sleep","level":1},
              {"index":"blur","level":10}
            ]
            """);
        pack["classes"]![1]!["subclasses"]![0]!["index"] = "pactos-malos-y";

        var errors = await ImportErrorsAsync(admin, pack);

        var prefix = "classes[0].subclasses[0].expandedSpellList";
        Assert.Contains(errors, e => e.StartsWith($"{prefix}[0].level:", StringComparison.Ordinal) && e.Contains("level 1", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"{prefix}[1].index:", StringComparison.Ordinal) && e.Contains("does not exist", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"{prefix}[3].index:", StringComparison.Ordinal) && e.Contains("repeated", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith($"{prefix}[4].level:", StringComparison.Ordinal));
        Assert.DoesNotContain(errors, e => e.StartsWith($"{prefix}[2]", StringComparison.Ordinal));
    }
}
