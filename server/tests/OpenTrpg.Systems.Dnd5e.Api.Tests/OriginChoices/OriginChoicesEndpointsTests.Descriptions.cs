using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.OriginChoices;

public partial class OriginChoicesEndpointsTests
{
    [Theory]
    [InlineData("elf", "high-elf", "wizard")]
    [InlineData("half-elf", null, "rogue")]
    [InlineData("dwarf", "hill-dwarf", "fighter")]
    [InlineData("dragonborn", null, "fighter")]
    public async Task Every_option_of_every_origin_choice_has_a_description(string race, string? subrace, string classIndex)
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var hero = await DraftAsync(s, race, subrace, classIndex);
        await PatchSheetAsync(s.Player, hero.Id, new { backgroundIndex = "acolyte" });

        var plan = await OriginAsync(s.Player, hero.Id);
        Assert.NotEmpty(plan.Choices);
        foreach (var choice in plan.Choices.Where(c => c.Source != OriginChoicesPlanner.ClassSource && c.Choose > 0))
        {
            Assert.NotEmpty(choice.Options);
            Assert.All(choice.Options, o => Assert.True(
                o.Description.Count > 0 && o.Description.All(d => !string.IsNullOrWhiteSpace(d)),
                $"{choice.Key}: «{o.Index}» no tiene descripción."));
        }
    }

    [Fact]
    public async Task Origin_languages_and_tools_explain_themselves()
    {
        var s = await factory.CreateCampaignScenarioAsync();
        var elf = await DraftAsync(s, "elf", "high-elf", "wizard");
        await PatchSheetAsync(s.Player, elf.Id, new { backgroundIndex = "acolyte" });
        var plan = await OriginAsync(s.Player, elf.Id);

        var languages = Assert.Single(plan.Choices, c => c.Key == "background.languages.base");
        var common = Assert.Single(languages.Options, o => o.Index == "Common");
        Assert.Equal("Standard language. Typical speakers: humans. Common script.", common.Description[0]);
        var deep = Assert.Single(languages.Options, o => o.Index == "Deep Speech");
        Assert.StartsWith("Exotic language.", deep.Description[0]);
        Assert.EndsWith("No script.", deep.Description[0]);
        var cantrip = Assert.Single(plan.Choices, c => c.Key == "race.subrace.cantrip");
        Assert.Single(Assert.Single(cantrip.Options, o => o.Index == "mage-hand").Description);

        var dwarf = await DraftAsync(s, "dwarf", "hill-dwarf", "barbarian");
        var tools = Assert.Single((await OriginAsync(s.Player, dwarf.Id)).Choices, c => c.Key == "race.tools.tool-proficiency");
        Assert.Equal("You choose proficiency with one of these tools: you add your proficiency bonus to the checks you make with them.", tools.Note);
        var smiths = Assert.Single(tools.Options, o => o.Index == "smiths-tools");
        Assert.Equal("Smith's Tools", smiths.Name);
        Assert.Contains("artisan's tools", Assert.Single(smiths.Description), StringComparison.OrdinalIgnoreCase);
        Assert.True(Guid.TryParse(smiths.ItemId, out _), $"itemId: {smiths.ItemId}");
        Assert.All(tools.Options, o => Assert.NotNull(o.ItemId));
        Assert.All(tools.Options, o => Assert.All(o.Description, d => Assert.DoesNotContain("bonificador de competencia", d, StringComparison.Ordinal)));
    }

    [Fact]
    public void Weapon_and_tool_descriptions_summarize_the_catalog_item()
    {
        var now = DateTimeOffset.UtcNow;
        var bow = ItemTemplate.CreateCatalog("srd", "arco-ejemplo", new Dnd5eItemData
        {
            Name = "Arco de ejemplo",
            Category = ItemCategory.Weapon,
            Subcategory = "Martial Ranged",
            DamageDice = "1d8",
            DamageType = "Piercing",
            Properties = ["ammunition", "heavy", "two-handed"],
            RangeNormal = 150,
            RangeLong = 600,
            Description = ["Texto de ejemplo."],
        }.ToTemplateData(), now);
        Assert.Equal(
            ["Weapon (martial ranged) · 1d8 piercing · range 150/600", "Properties: ammunition, heavy, two-handed.", "Texto de ejemplo."],
            OriginOptionDescriptions.Weapon(bow));

        var sword = ItemTemplate.CreateCatalog("srd", "espada-ejemplo", new Dnd5eItemData
        {
            Name = "Espada de ejemplo",
            Category = ItemCategory.Weapon,
            Subcategory = "Simple Melee",
            DamageDice = "1d6",
            DamageType = "slashing",
            VersatileDice = "1d8",
            Properties = ["versatile"],
        }.ToTemplateData(), now);
        Assert.Equal(["Weapon (simple melee) · 1d6 slashing · versatile (1d8)", "Properties: versatile."], OriginOptionDescriptions.Weapon(sword));

        var wand = ItemTemplate.CreateCatalog("srd", "varita-ejemplo", new Dnd5eItemData { Name = "Varita de ejemplo", Category = ItemCategory.Weapon, Subcategory = "Weapon" }.ToTemplateData(), now);
        Assert.Equal(["Weapon"], OriginOptionDescriptions.Weapon(wand));

        var picks = ItemTemplate.CreateCatalog("srd", "ganzuas-ejemplo", new Dnd5eItemData
        {
            Name = "Ganzúas de ejemplo",
            Category = ItemCategory.Tool,
            Subcategory = "Other Tools",
            Description = ["Sirven para abrir cerraduras."],
        }.ToTemplateData(), now);
        Assert.Equal(["Sirven para abrir cerraduras."], OriginOptionDescriptions.Tool(picks));
        var lute = ItemTemplate.CreateCatalog("srd", "laud-ejemplo", new Dnd5eItemData { Name = "Laúd de ejemplo", Category = ItemCategory.Tool, Subcategory = "Musical Instrument" }.ToTemplateData(), now);
        Assert.Empty(OriginOptionDescriptions.Tool(lute));
        Assert.Empty(OriginOptionDescriptions.Tool(null));
        Assert.Equal("You choose proficiency with one of these tools: you add your proficiency bonus to the checks you make with them.", OriginOptionDescriptions.ToolChoiceNote(1));
        Assert.StartsWith("You choose proficiency with 2 of these tools:", OriginOptionDescriptions.ToolChoiceNote(2), StringComparison.Ordinal);
    }

    [Fact]
    public void The_language_descriptions_cover_the_srd_dataset()
    {
        using var stream = File.OpenRead(SrdFile("5e-SRD-Languages.json"));
        using var json = System.Text.Json.JsonDocument.Parse(stream);
        var dataset = json.RootElement.EnumerateArray().ToList();
        Assert.Equal(dataset.Count, OriginOptionDescriptions.Languages.Count);
        foreach (var language in dataset)
        {
            var name = language.GetProperty("name").GetString()!;
            var info = Assert.Single(OriginOptionDescriptions.Languages, l => l.Name == name);
            Assert.Equal(language.GetProperty("type").GetString() == "Exotic", info.Exotic);
            Assert.Equal(language.TryGetProperty("script", out var script) && script.ValueKind == System.Text.Json.JsonValueKind.String, info.Script is not null);
            var desc = language.TryGetProperty("desc", out var d) && d.ValueKind == System.Text.Json.JsonValueKind.String ? d.GetString() : null;
            Assert.Equal(desc, info.Description);
        }

        Assert.Equal(OpenTrpg.Systems.Dnd5e.Domain.Catalog.SrdLanguages.All.Order(), OriginOptionDescriptions.Languages.Select(l => l.Name).Order());
    }

    private static string SrdFile(string name)
    {
        for (var dir = new DirectoryInfo(AppContext.BaseDirectory); dir is not null; dir = dir.Parent)
        {
            var candidate = Path.Combine(dir.FullName, "src", "Systems", "Dnd5e", "seed", "srd", name);
            if (File.Exists(candidate))
            {
                return candidate;
            }
        }

        throw new FileNotFoundException(name);
    }
}
