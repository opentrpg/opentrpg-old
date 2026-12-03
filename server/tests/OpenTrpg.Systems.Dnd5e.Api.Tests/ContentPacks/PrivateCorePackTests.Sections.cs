using System.Net;
using System.Net.Http.Json;
using System.Text;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task<ContentPackImportResultDto> ImportAsync(HttpClient admin, string path)
    {
        var response = await admin.PostAsync(PacksUrl, new StringContent(await File.ReadAllTextAsync(path), Encoding.UTF8, "application/json"));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
        var result = (await response.Content.ReadFromJsonAsync<ContentPackImportResultDto>())!;
        Assert.Equal((PackId, 1, "dnd5e"), (result.Id, result.FormatVersion, result.SystemId));
        Assert.Equal(41, result.Counts["feats"]);
        Assert.Equal(28, result.Counts["subclasses"]);
        Assert.Equal(42, result.Counts["spells"]);
        Assert.Equal(12, result.Counts["backgrounds"]);
        Assert.True(result.Counts["subraces"] >= 4, $"Subraces: {result.Counts["subraces"]}.");
        Assert.True(result.Counts["options"] >= 41 + 16 + 17, $"Options: {result.Counts["options"]}.");
        Assert.True(result.Counts["levelChoices"] >= 40, $"Choices: {result.Counts["levelChoices"]}.");
        Assert.Equal(1, result.Counts["rollTables"]);

        return result;
    }

    private async Task CatalogAsync(HttpClient admin, ContentPackImportResultDto result)
    {
        foreach (var classIndex in Classes)
        {
            var detail = await GetAsync<ClassDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/classes/{classIndex}");
            Assert.Contains(detail.Subclasses, s => s.Source == PackId && s.Index.StartsWith($"{PackId}-", StringComparison.Ordinal));
        }

        Assert.Equal(9, result.Counts["raceExtensions"]);
        var elf = await GetAsync<RaceDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/races/elf");
        var drow = Assert.Single(elf.Subraces, s => s.Index == $"{PackId}-dark-elf");
        Assert.Contains(drow.AbilityBonuses, b => b is { Ability: "cha", Bonus: 1 });
        Assert.Contains(drow.Traits, t => t.Name == "Sunlight Sensitivity");
        Assert.NotNull(drow.Grants);
        Assert.Contains("hand-crossbows", drow.Grants!.Weapons);
        Assert.Contains(drow.Grants.Spells, sp => sp is { Index: "darkness", MinLevel: 5 });
        var woodElf = Assert.Single(elf.Subraces, s => s.Index == $"{PackId}-wood-elf");
        Assert.Equal(35, woodElf.Speed);
        var dwarf = await GetAsync<RaceDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/races/dwarf");
        Assert.Contains(dwarf.Subraces, s => s.Index == $"{PackId}-mountain-dwarf");
        var variantHuman = await GetAsync<RaceDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/races/{PackId}-variant-human");
        Assert.NotNull(variantHuman.Choices?.Feats);

        Assert.NotNull(variantHuman.HeightWeight);
        foreach (var raceIndex in new[] { "dwarf", "elf", "halfling", "gnome", "human", "dragonborn", "half-elf", "half-orc", "tiefling" })
        {
            var race = await GetAsync<RaceDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/races/{raceIndex}");
            Assert.True(race.HeightWeight is not null, $"{raceIndex} has no height and weight table.");
            Assert.All(race.Subraces.Where(s => s.Source == PackId), s => Assert.NotNull(s.HeightWeight));
        }

        var backgrounds = await GetAsync<List<BackgroundDto>>(admin, "/api/v1/systems/dnd5e/catalog/backgrounds");
        var sage = Assert.Single(backgrounds, b => b.Index == $"{PackId}-sage");
        Assert.Equal(["Arcana", "History"], sage.Choices!.Skills.SelectMany(g => g.Fixed).Select(f => f.Name).Order());
        Assert.NotNull(sage.Personality);
        Assert.Equal((8, 6, 6, 6), (sage.Personality!.Traits.Count, sage.Personality.Ideals.Count, sage.Personality.Bonds.Count, sage.Personality.Flaws.Count));
        Assert.NotNull(sage.StartingEquipment);
        Assert.Equal(12, backgrounds.Count(b => b.Source == PackId));

        var hex = await GetAsync<SpellDetailDto>(admin, $"/api/v1/systems/dnd5e/catalog/spells/{PackId}-hex");
        Assert.Equal((1, "Enchantment", true), (hex.Level, hex.School, hex.Concentration));
        Assert.Contains("warlock", hex.ClassIndexes);
    }

    private async Task FighterAsync(CampaignScenario s)
    {
        var hero = await ActiveFighterAsync(s, level: 2);
        var plan = await PlanAsync(s.Player, hero.Id);
        var subclass = Assert.Single(plan.Choices, c => c.Kind == "Subclass");
        Assert.Contains(subclass.Options, o => o.Index == $"{PackId}-battle-master");
        Assert.Contains(subclass.Options, o => o.Index == $"{PackId}-eldritch-knight");
        var maneuvers = Assert.Single(plan.Choices, c => c.Key == "maniobras");
        Assert.Equal(($"{PackId}-battle-master", 3, 16), (maneuvers.SubclassIndex, maneuvers.Required, maneuvers.Options.Count));
        Assert.DoesNotContain(plan.Choices, c => c.Key.StartsWith("recurso-", StringComparison.Ordinal));
        var tool = Assert.Single(plan.Choices, c => c.Key == "herramienta-de-artesano");
        Assert.Contains(tool.Options, o => o is { Index: "smiths-tools", Name: "Smith's Tools", ItemId: not null });

        var knightCantrips = Assert.Single(plan.Choices, c => c.Key == "trucos" && c.SubclassIndex == $"{PackId}-eldritch-knight");
        Assert.Equal(2, knightCantrips.Required);
        Assert.Contains(knightCantrips.Options, o => o.Index == "fire-bolt");
        var knightSpells = Assert.Single(plan.Choices, c => c.Key == "conjuros" && c.SubclassIndex == $"{PackId}-eldritch-knight");
        Assert.Equal(3, knightSpells.Required);
        Assert.NotEmpty(knightSpells.Options);
        Assert.All(knightSpells.Options, o => Assert.Equal(1, o.SpellLevel));
        Assert.Contains(knightSpells.Options, o => o.Index == "shield");
        Assert.Contains(knightSpells.Options, o => o.Index == $"{PackId}-chromatic-orb");

        var level3 = await ApplyAsync(s.Player, hero.Id, new
        {
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { $"{PackId}-battle-master" } },
                new { key = "maniobras", selected = new[] { $"{PackId}-maneuver-parry", $"{PackId}-maneuver-riposte", $"{PackId}-maneuver-trip-attack" } },
                new { key = "herramienta-de-artesano", selected = new[] { "smiths-tools" } },
            },
        });
        Assert.Equal($"{PackId}-battle-master", level3.Classes.Single().SubclassIndex);
        var superiority = Assert.Single(level3.Resources, r => r.Key == $"{PackId}-superiority-dice");
        Assert.Equal((4, "ShortRest", true, "d8"), (superiority.Max, superiority.Recharge, superiority.IsAuto, superiority.Dice));
        Assert.Contains("Combat Superiority", superiority.Source);
        Assert.Contains(level3.Proficiencies, p => p is { Type: "Tool", Key: "smiths-tools" });

        await GrantAsync(s, hero.Id);
        var asi = Assert.Single((await PlanAsync(s.Player, hero.Id)).Choices, c => c.Kind == "AsiOrFeat");
        var feats = asi.Options.Where(o => o.Index.StartsWith($"{PackId}-feat-", StringComparison.Ordinal)).ToList();
        Assert.Equal(41, feats.Count);
        Assert.All(feats, f => Assert.NotEmpty(f.Description));
        Assert.Contains(feats, f => f.EffectsPreview.Any(e => e.Field == "initiative" && e.Value == 5));
        var rookie = Assert.Single(asi.Options, o => o.Index == $"{PackId}-feat-alert");
        Assert.True(rookie.Eligible);
    }
}
