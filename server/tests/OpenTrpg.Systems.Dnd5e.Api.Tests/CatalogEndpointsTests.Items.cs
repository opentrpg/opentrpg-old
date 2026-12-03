using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public partial class CatalogEndpointsTests
{
    [Fact]
    public async Task Item_search_is_case_insensitive()
    {
        var page = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?search=SWORD&pageSize=200");

        Assert.Contains(page.Items, i => i.Name == "Longsword");
        Assert.All(page.Items, i => Assert.Contains("sword", i.Name, StringComparison.OrdinalIgnoreCase));
    }

    [Fact]
    public async Task Longsword_costs_1500_copper_and_is_versatile()
    {
        var longsword = await FindItemAsync("Longsword");

        Assert.Equal("Weapon", longsword.Category);
        Assert.Equal("Martial Melee", longsword.Subcategory);
        Assert.Equal(1500, longsword.CostCp);
        Assert.Equal(3m, longsword.WeightLb);
        Assert.Equal(("1d8", "Slashing", "1d10"), (longsword.DamageDice, longsword.DamageType, longsword.VersatileDice));
        Assert.Contains("versatile", longsword.Properties);
        Assert.True(longsword.IsCatalog);
        Assert.Null(longsword.Rarity);
    }

    [Fact]
    public async Task Thrown_and_ranged_weapons_have_ranges()
    {
        var dagger = await FindItemAsync("Dagger");
        Assert.Equal((20, 60), (dagger.RangeNormal, dagger.RangeLong));

        var longbow = await FindItemAsync("Longbow");
        Assert.Equal((150, 600), (longbow.RangeNormal, longbow.RangeLong));
    }

    [Fact]
    public async Task Chain_mail_has_base_ac_16_without_dex_and_needs_strength_13()
    {
        var chainMail = await FindItemAsync("Chain Mail");

        Assert.Equal("Armor", chainMail.Category);
        Assert.Equal("Heavy Armor", chainMail.Subcategory);
        Assert.Equal(16, chainMail.ArmorClassBase);
        Assert.False(chainMail.AddDexModifier);
        Assert.Equal(13, chainMail.StrengthMinimum);
        Assert.True(chainMail.StealthDisadvantage);
        Assert.Equal(7500, chainMail.CostCp);

        var shield = await FindItemAsync("Shield");
        Assert.Equal("Shield", shield.Category);
        Assert.Equal(2, shield.ArmorClassBase);
    }

    [Fact]
    public async Task Magic_items_with_variants_import_each_variant_as_an_item()
    {
        var page = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?search=healing&category=Consumable&pageSize=200");
        var names = page.Items.Select(i => i.Name).ToList();

        Assert.Contains("Potion of Greater Healing", names);
        Assert.Contains("Potion of Superior Healing", names);
        Assert.Contains("Potion of Supreme Healing", names);
        Assert.Equal(2, names.Count(n => n == "Potion of Healing"));
        Assert.Contains(page.Items, i => i.Index == "potion-of-healing" && i.Rarity == "Varies");
        Assert.Contains(page.Items, i => i.Index == "potion-of-healing-common" && i.Rarity == "Common");
        Assert.Contains(page.Items, i => i.Index == "potion-of-healing-supreme" && i.Rarity == "VeryRare");
        Assert.All(page.Items.Where(i => i.Name.StartsWith("Potion", StringComparison.Ordinal)), i => Assert.Equal("Potion", i.Subcategory));

        var ammunition = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?search=ammunition,&pageSize=200");
        Assert.Contains(ammunition.Items, i => i.Name == "Ammunition, +3" && i.Rarity == "VeryRare");
    }

    [Fact]
    public async Task Magic_weapons_keep_their_category_and_rarity()
    {
        var page = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?search=vorpal");
        var vorpal = Assert.Single(page.Items);

        Assert.Equal("Weapon", vorpal.Category);
        Assert.Equal("Legendary", vorpal.Rarity);
        Assert.True(vorpal.RequiresAttunement);
        Assert.Null(vorpal.CostCp);

        var detail = await GetAsync<ItemDetailDto>($"{Base}/items/{vorpal.Id}");
        Assert.NotEmpty(detail.Description);
    }

    [Fact]
    public async Task Items_filter_by_category_and_rarity()
    {
        var tools = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?category=tool&pageSize=200");
        Assert.Equal(31, tools.Total);
        Assert.All(tools.Items, i => Assert.Equal("Tool", i.Category));

        var veryRare = await GetAsync<PagedResult<ItemSummaryDto>>($"{Base}/items?rarity=very-rare&pageSize=10&page=2");
        Assert.Equal(10, veryRare.Items.Count);
        Assert.All(veryRare.Items, i => Assert.Equal("VeryRare", i.Rarity));
        Assert.True(veryRare.Total > 20);
    }

    [Fact]
    public async Task Item_query_is_validated()
    {
        var client = await ClientAsync();

        var response = await client.GetAsync($"{Base}/items?category=spaceship&rarity=mythic");

        Assert.Equal(HttpStatusCode.BadRequest, response.StatusCode);
        var problem = await response.ReadProblemAsync();
        Assert.True(problem.HasFieldError("category"));
        Assert.True(problem.HasFieldError("rarity"));
    }
}
