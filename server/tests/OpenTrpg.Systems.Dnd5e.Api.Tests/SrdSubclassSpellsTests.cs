using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed partial class SrdSubclassSpellsTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    private static readonly Dictionary<string, Dictionary<int, string[]>> Tables = new(StringComparer.Ordinal)
    {
        ["life"] = new()
        {
            [1] = ["bless", "cure-wounds"],
            [3] = ["lesser-restoration", "spiritual-weapon"],
            [5] = ["beacon-of-hope", "revivify"],
            [7] = ["death-ward"],
            [9] = ["mass-cure-wounds", "raise-dead"],
        },
        ["devotion"] = new()
        {
            [3] = ["protection-from-evil-and-good", "sanctuary"],
            [5] = ["lesser-restoration", "zone-of-truth"],
            [9] = ["beacon-of-hope", "dispel-magic"],
            [13] = ["freedom-of-movement", "guardian-of-faith"],
            [17] = ["commune", "flame-strike"],
        },
        ["land"] = new()
        {
            [3] = ["hold-person", "spike-growth"],
            [5] = ["sleet-storm", "slow"],
            [7] = ["freedom-of-movement", "ice-storm"],
            [9] = ["commune-with-nature", "cone-of-cold"],
        },
    };

    [Theory]
    [InlineData("cleric", "life", 9)]
    [InlineData("paladin", "devotion", 17)]
    [InlineData("druid", "land", 9)]
    public async Task Srd_subclass_spells_are_always_prepared_outside_the_prepared_maximum(string classIndex, string subclass, int lastLevel)
    {
        var table = Tables[subclass];
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, "Devoto");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            raceIndex = "human",
            classes = new[] { new { classIndex, subclassIndex = classIndex == "cleric" ? subclass : null, level = 1 } },
            baseAbilities = new { str = 10, dex = 10, con = 12, @int = 10, wis = 16, cha = 16 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);

        for (var level = 1; level <= lastLevel; level++)
        {
            if (level > 1)
            {
                await LevelUpAsync(s, hero.Id, subclass);
            }

            if (!table.ContainsKey(level))
            {
                continue;
            }

            var sheet = await s.Player.GetCharacterAsync(hero.Id);
            var expected = table.Where(e => e.Key <= level).SelectMany(e => e.Value).Order(StringComparer.Ordinal).ToList();
            var always = sheet.Spells.Where(sp => sp.AlwaysPrepared).ToList();
            Assert.Equal(subclass, Assert.Single(sheet.Classes).SubclassIndex);
            Assert.Equal(expected, always.Select(sp => sp.SpellIndex).Order(StringComparer.Ordinal));
            Assert.All(always, sp => Assert.True(sp.IsPrepared && sp.ClassIndex == classIndex));

            var url = $"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/spell-preparation";
            var preparation = Assert.Single((await s.Player.Client.GetFromJsonAsync<SpellPreparationDto>(url))!.Classes);
            Assert.Equal(PreparedMax(classIndex, level), preparation.Max);
            Assert.Equal(expected, preparation.AlwaysPrepared.Select(a => a.Index).Order(StringComparer.Ordinal));
            Assert.DoesNotContain(preparation.Prepared, expected.Contains);
        }
    }

    private static int PreparedMax(string classIndex, int level) => 3 + (classIndex == "paladin" ? level / 2 : level);
}
