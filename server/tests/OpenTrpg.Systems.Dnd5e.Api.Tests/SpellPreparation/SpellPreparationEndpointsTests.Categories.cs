using System.Net;
using System.Net.Http.Json;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Domain.Catalog;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Xunit.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.SpellPreparation;

public partial class SpellPreparationEndpointsTests
{
    [Fact]
    public async Task Spells_carry_their_category_in_the_catalog()
    {
        var client = (await factory.CreateSignedInUserAsync("Lectora")).Client;
        var expected = new Dictionary<string, string>
        {
            ["cure-wounds"] = "Healing",
            ["fireball"] = "Damage",
            ["hold-person"] = "Control",
            ["bless"] = "Buff",
            ["shield"] = "Defense",
            ["find-familiar"] = "Summoning",
            ["detect-magic"] = "Utility",
        };

        foreach (var (index, category) in expected)
        {
            var detail = await client.GetFromJsonAsync<SpellDetailDto>($"/api/v1/systems/dnd5e/catalog/spells/{index}");
            Assert.Equal((index, category), (index, detail!.Category));
        }

        using var page = await client.GetFromJsonAsync<JsonDocument>("/api/v1/systems/dnd5e/catalog/spells?search=fireball");
        Assert.Contains(page!.RootElement.GetProperty("items").EnumerateArray(), i => i.GetProperty("category").GetString() == "Damage");
    }

    [Fact]
    public async Task Every_srd_spell_has_a_category()
    {
        factory.CreateClient().Dispose();

        await factory.WithDbAsync(async db =>
        {
            var spells = await db.Set<SpellDefinition>().AsNoTracking().Where(x => x.Source == Dnd5eCatalogSources.Srd).ToListAsync();
            Assert.Equal(319, spells.Count);
            Assert.All(spells, sp => Assert.True(Enum.IsDefined(sp.Category), sp.Index));

            var counts = spells.GroupBy(sp => sp.Category).ToDictionary(g => g.Key, g => g.Count());
            output.WriteLine(string.Join(", ", counts.OrderBy(c => c.Key).Select(c => $"{c.Key}: {c.Value}")));
            Assert.Equal(
                new Dictionary<SpellCategory, int>
                {
                    [SpellCategory.Utility] = 116,
                    [SpellCategory.Healing] = 17,
                    [SpellCategory.Damage] = 58,
                    [SpellCategory.Control] = 54,
                    [SpellCategory.Buff] = 29,
                    [SpellCategory.Defense] = 26,
                    [SpellCategory.Summoning] = 19,
                },
                counts);
            Assert.Equal(SpellCategory.Healing, spells.Single(sp => sp.Index == "cure-wounds").Category);
            Assert.Equal(SpellCategory.Damage, spells.Single(sp => sp.Index == "fireball").Category);
            Assert.Equal(SpellCategory.Control, spells.Single(sp => sp.Index == "hold-person").Category);
            Assert.Equal(SpellCategory.Buff, spells.Single(sp => sp.Index == "bless").Category);
            Assert.Equal(SpellCategory.Defense, spells.Single(sp => sp.Index == "shield").Category);
            Assert.Equal(SpellCategory.Summoning, spells.Single(sp => sp.Index == "find-familiar").Category);
        });
    }
}
