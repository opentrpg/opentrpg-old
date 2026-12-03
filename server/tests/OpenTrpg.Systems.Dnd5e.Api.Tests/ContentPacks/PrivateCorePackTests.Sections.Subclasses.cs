using System.Globalization;
using System.Net;
using System.Net.Http.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task GrantedSpellsAsync(CampaignScenario s)
    {
        foreach (var (classIndex, subclass) in SrdSubclasses().Where(x => GrantedSpells(x.Subclass).Any()))
        {
            var subclassIndex = Str(subclass, "index")!;
            var subclassLevel = SubclassLevel(classIndex);
            var granted = GrantedSpells(subclass).ToList();
            var target = granted.Select(g => g.Level).Where(l => l > subclassLevel).Order().FirstOrDefault();
            if (target == 0)
            {
                continue;
            }

            var hero = await ActiveAsync(s, classIndex, subclassIndex, target - 1);
            var plan = await PlanAsync(s.Player, hero.Id);
            AssertPlanShape(plan, subclassIndex);
            var sheet = await ApplyAsync(s.Player, hero.Id, new { hitPointsRolled = 5, choices = FirstAnswers(plan, subclassIndex) });
            var reached = granted.Where(g => g.Level <= target).Select(g => g.Index).ToHashSet(StringComparer.Ordinal);
            Assert.All(reached, index => Assert.Contains(sheet.Spells, sp => sp.SpellIndex == index && sp.AlwaysPrepared));
            Assert.All(granted.Where(g => !reached.Contains(g.Index)), g => Assert.DoesNotContain(sheet.Spells, sp => sp.SpellIndex == g.Index));
            AssertResources(sheet, subclass, target);
            return;
        }
    }

    private async Task SubclassCastingAsync(CampaignScenario s)
    {
        if (SrdSubclasses().FirstOrDefault(x => x.Subclass["spellcasting"] is JsonObject) is not { Subclass: not null } found)
        {
            return;
        }

        var casting = found.Subclass["spellcasting"]!;
        var subclassIndex = Str(found.Subclass, "index")!;
        var level = Math.Max(Int(casting, "fromLevel", 1), SubclassLevel(found.ClassIndex));
        var sheet = await SheetAsync(s, found.ClassIndex, subclassIndex, level);
        var entry = Assert.Single(sheet.Sheet.Spellcasting, c => c.ClassIndex == found.ClassIndex);
        Assert.Equal(Str(casting, "ability"), entry.Ability);
        Assert.Equal(TableAt(casting["spellsKnown"], level), entry.SpellsKnownMax);
        Assert.Equal(TableAt(casting["cantripsKnown"], level), entry.CantripsKnownMax);
        var firstSlots = Str(casting, "progression") switch { "third" => 3, "half" => 2, _ => 1 };
        if (level >= firstSlots && Str(casting, "progression") != "table")
        {
            Assert.Contains(sheet.SpellSlots, sl => sl.Max > 0);
        }

        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(sheet.Id)).StatusCode);
        await GrantAsync(s, sheet.Id);
        var plan = await PlanAsync(s.Player, sheet.Id);
        AssertPlanShape(plan, subclassIndex);
        foreach (var choice in Objects(found.Subclass["levelChoices"]).Where(c => Int(c, "level") == level + 1))
        {
            var kind = Str(choice, "kind");
            var table = casting[kind == "CantripsKnown" ? "cantripsKnown" : "spellsKnown"];
            var expected = choice["choose"] is not null ? Int(choice, "choose") : (TableAt(table, level + 1) ?? 0) - (TableAt(table, level) ?? 0);
            if (kind is not ("SpellsKnown" or "CantripsKnown") || expected <= 0)
            {
                continue;
            }

            var planned = Assert.Single(plan.Choices, c => c.Key == Str(choice, "key") && c.SubclassIndex == subclassIndex);
            Assert.Equal(expected, planned.Required);
            Assert.NotEmpty(planned.Options);
            Assert.All(planned.Options, o => Assert.Equal(kind == "CantripsKnown", o.SpellLevel == 0));
        }
    }

    private async Task EarlySubclassChoiceAsync(CampaignScenario s)
    {
        foreach (var (classIndex, subclass) in SrdSubclasses())
        {
            var choice = Objects(subclass["levelChoices"]).FirstOrDefault(c => Int(c, "level") <= 2 && Int(c, "choose") > 0 && Str(c, "kind") != "Subclass");
            if (choice is null || SubclassLevel(classIndex) != 1)
            {
                continue;
            }

            var hero = await ActiveAsync(s, classIndex, null, 1);
            var plan = await PlanAsync(s.Player, hero.Id);
            AssertPlanShape(plan, null);
            Assert.Contains(plan.Choices, c => c.Key == Str(choice, "key") && c.SubclassIndex == Str(subclass, "index"));
            return;
        }
    }

    private async Task CompanionAsync(CampaignScenario s)
    {
        var found = SrdSubclasses()
            .SelectMany(x => Features(x.Subclass).Where(f => f.Feature["companion"] is JsonObject).Select(f => (x.ClassIndex, x.Subclass, f.Level, f.Feature)))
            .FirstOrDefault();
        if (found.Feature is null)
        {
            return;
        }

        var level = Math.Max(found.Level, SubclassLevel(found.ClassIndex));
        var sheet = await SheetAsync(s, found.ClassIndex, Str(found.Subclass, "index"), level);
        Assert.True(sheet.CompanionPending);
        var feature = sheet.CompanionFeature!;
        var filter = feature.Creatures.Filter;
        if (found.Feature["companion"]?["creatures"]?["filter"]?["maxChallengeRating"] is JsonValue declared)
        {
            Assert.Equal(declared.GetValue<double>(), (double)filter!.MaxChallengeRating, 3);
        }

        var creature = feature.Creatures.Options.FirstOrDefault()?.Index;
        if (creature is null && filter is not null)
        {
            var cr = filter.MaxChallengeRating.ToString(CultureInfo.InvariantCulture);
            var beasts = await GetAsync<List<CreatureSummaryDto>>(s.Player.Client, $"{CatalogUrl}/creatures?type={filter.Types[0]}&maxCr={cr}");
            creature = beasts.First(b => filter.Sizes.Count == 0 || filter.Sizes.Contains(b.Size, StringComparer.OrdinalIgnoreCase)).Index;
        }

        var chosen = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(sheet.Id)}/companion", new
        {
            beastIndex = creature,
            name = "Companion",
            ability = feature.AbilityChoice?.From[0],
            archetype = feature.Archetypes.FirstOrDefault()?.Key,
        });
        Assert.True(chosen.StatusCode == HttpStatusCode.OK, await chosen.Content.ReadAsStringAsync());
        var withCompanion = (await chosen.Content.ReadFromJsonAsync<CharacterDetailDto>())!;
        var companion = withCompanion.Companion!;
        Assert.Equal(creature, companion.BeastIndex);
        Assert.True(companion.HitPointsMax > 0);
    }
}
