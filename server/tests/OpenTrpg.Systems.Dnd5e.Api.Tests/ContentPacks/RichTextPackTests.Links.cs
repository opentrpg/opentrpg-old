using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RichTextPackTests
{
    [Fact]
    public async Task Allowed_markup_imports_and_labelless_links_get_the_target_name_on_read()
    {
        await ImportedAsync();
        var s = await factory.CreateCampaignScenarioAsync();

        var glow = await s.Player.Client.GetFromJsonAsync<SpellDetailDto>($"{CatalogUrl}/spells/rt-main-glow");

        Assert.Equal("A **soft** light with *gentle* and _quiet_ edges.\nA second line.", glow!.Description[0]);
        Assert.Equal("| A | B |\n|:-:|--|\n| x | [[spell:rt-base-ember|Ember Mote]] |\n| y | [[spell:rt-base-ember|Ember]] |", glow.Description[9]);
        Assert.Equal(
            "See [[spell:rt-main-spark|Spark Mote]], [[condition:blinded|Blinded]], [[spell:rt-base-ember|Ember Mote]] and [[feat:rt-base-steady|Steady Hands]].",
            glow.Description[10]);
        var spark = await s.Player.Client.GetFromJsonAsync<SpellDetailDto>($"{CatalogUrl}/spells/rt-main-spark");
        Assert.Equal("Read [[feat:rt-main-keen|Keen Lantern]].", spark!.Description[0]);
    }

    [Fact]
    public async Task The_option_route_serves_feats_and_options_and_answers_404_for_an_unknown_index()
    {
        await ImportedAsync();
        var s = await factory.CreateCampaignScenarioAsync();

        var keen = await s.Player.Client.GetFromJsonAsync<OptionDetailDto>($"{CatalogUrl}/options/rt-main-keen");

        Assert.Equal(("rt-main-keen", "Keen Lantern", "feats", "Wisdom 13", "rt-main"), (keen!.Index, keen.Name, keen.SetId, keen.PrerequisitesText, keen.Source));
        Assert.Equal("When a lantern is lit", keen.Trigger);
        Assert.Equal(["You can read by [[spell:rt-main-glow|Lantern Glow]]."], keen.Description);
        var style = await s.Player.Client.GetFromJsonAsync<OptionDetailDto>($"{CatalogUrl}/options/fighting-style-archery");
        Assert.Equal("fighting-styles", style!.SetId);

        var missing = await s.Player.Client.GetAsync($"{CatalogUrl}/options/rt-main-none");
        Assert.Equal(HttpStatusCode.NotFound, missing.StatusCode);
        Assert.Contains("Option not found.", await missing.Content.ReadAsStringAsync());
    }

    [Fact]
    public async Task Links_reach_only_the_srd_the_own_pack_and_the_required_packs()
    {
        var validator = await StandalonePackValidator.CreateAsync();
        Assert.Empty(await validator.AddAsync(Stream(BasePack)));
        Assert.Empty(await validator.AddAsync(Stream(OtherPack)));
        const string Linking = """
            { "formatVersion": 1, "id": "rt-link", "name": "Rich text link", "version": "1", "requires": [ __REQUIRES__ ],
              "conditions": [ { "index": "rt-link-dazed", "name": "Dazed", "description": [
                "[[spell:rt-other-mist]] [[spell:rt-base-ember]] [[condition:rt-link-dazed]] [[spell:fireball]] [[item:longsword]]" ] } ] }
            """;

        var unrequired = await validator.AddAsync(Stream(Linking.Replace("__REQUIRES__", "\"rt-base\"", StringComparison.Ordinal)));
        var required = await validator.AddAsync(Stream(Linking.Replace("__REQUIRES__", "\"rt-base\", \"rt-other\"", StringComparison.Ordinal)));

        Assert.Equal(
            "conditions[0].description[0]: The link target spell:rt-other-mist is not in the SRD, this pack or the packs in requires; fix the index or add its pack to requires.",
            Assert.Single(unrequired));
        Assert.Empty(required);
    }

    [Fact]
    public void Lore_links_stay_untouched_and_a_missing_target_keeps_its_index_as_label()
    {
        const string Text = "See [[old-tower]], [[old-tower|Old Tower]], [[spell:gone]] and [[rule:kept|Kept]].";

        Assert.Equal([new CatalogLinkTarget("spell", "gone")], CatalogLinks.Labelless(Text));
        Assert.Equal(
            "See [[old-tower]], [[old-tower|Old Tower]], [[spell:gone|gone]] and [[rule:kept|Kept]].",
            CatalogLinks.WithLabels(Text, _ => null));
    }

    private static MemoryStream Stream(string json) => new(Encoding.UTF8.GetBytes(json));
}
