using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class RequirementsPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class RequirementsPackTests(RequirementsPackApiFactory factory) : IClassFixture<RequirementsPackApiFactory>
{
    [Fact]
    public async Task Every_prerequisite_of_an_option_becomes_a_requirement_with_its_state()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var fighter = await LevelAsync(s, null, 2, "Guerrera de requisitos");

        var choice = Assert.Single((await PlanAsync(s.Player, fighter.Id)).Choices, c => c.Key == "maniobra-ejemplo");
        RequirementDto Only(string index) => Assert.Single(choice.Options.Single(o => o.Index == $"reqs-ejemplo-{index}").Requirements);

        var free = choice.Options.Single(o => o.Index == "reqs-ejemplo-libre");
        Assert.Empty(free.Requirements);
        Assert.Equal(Trigger, free.Trigger);

        var level = Only("nivel");
        Assert.Equal((RequirementStates.Unmet, "You have 3"), (level.State, level.Reason));
        Assert.StartsWith("Fighter level 5", level.Label, StringComparison.Ordinal);
        Assert.Equal(("Strength 13", RequirementStates.Met, (string?)null), (Only("fuerza").Label, Only("fuerza").State, Only("fuerza").Reason));

        var anyOf = Only("alterna");
        Assert.Equal(("Intelligence 16 or Wisdom 16", RequirementStates.Met), (anyOf.Label, anyOf.State));
        var none = Only("alterna-no");
        Assert.Equal(RequirementStates.Unmet, none.State);
        Assert.Contains("you have 12", none.Reason, StringComparison.Ordinal);

        Assert.Equal((RequirementStates.Unmet, "You do not have it"), (Only("cadena").State, Only("cadena").Reason));
        Assert.Equal((RequirementStates.Unmet, "You have no race"), (Only("raza").State, Only("raza").Reason));
        Assert.Equal((RequirementStates.Unmet, "You cast no spells"), (Only("arcana").State, Only("arcana").Reason));
        Assert.Equal(("Proficiency with heavy armor", RequirementStates.Unmet, "You do not have it"), (Only("pesada").Label, Only("pesada").State, Only("pesada").Reason));
        Assert.Equal(RequirementStates.Unmet, Only("lanzador").State);
        Assert.Equal(("Subclass Senda de Ejemplo", RequirementStates.Unmet), (Only("senda").Label, Only("senda").State));

        var narrative = choice.Options.Single(o => o.Index == "reqs-ejemplo-narrativa");
        var judged = Assert.Single(narrative.Requirements);
        Assert.Equal(("Haber cruzado el mar de ejemplo.", RequirementStates.Judged, (string?)null), (judged.Label, judged.State, judged.Reason));
        Assert.True(narrative.Eligible);

        Assert.All(choice.Options, o => Assert.Equal(o.Eligible, ElementConditions.IsAvailable(o.Requirements)));
    }

    [Fact]
    public async Task Every_feature_of_the_class_and_subclass_carries_its_level_and_trigger()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var fighter = await LevelAsync(s, Subclass, 3, "Guerrero de la senda");

        var features = fighter.System().Features;
        var reflex = Assert.Single(features, f => f.Index == "reqs-ejemplo-reflejo");
        Assert.Equal((Subclass, "Senda de Ejemplo", 3, Trigger), (reflex.SubclassIndex, reflex.SubclassName, reflex.Level, reflex.Trigger));
        Assert.Equal(RequirementStates.Met, Assert.Single(reflex.Requirements).State);

        var mastery = Assert.Single(features, f => f.Index == "reqs-ejemplo-maestria");
        var level = Assert.Single(mastery.Requirements);
        Assert.Equal(("Level 7 of Fighter", RequirementStates.Unmet, "You have 3", "Senda de Ejemplo"), (level.Label, level.State, level.Reason, level.Source));
        Assert.Contains(features, f => f.SubclassIndex is null && f.Level == 2 && f.Requirements.All(r => r.State == RequirementStates.Met));
        Assert.Contains(features, f => f.SubclassIndex is null && f.Level == 20 && f.Requirements.Single().State == RequirementStates.Unmet);
    }

    [Fact]
    public async Task Concentration_and_ritual_are_normalized_from_the_flag_or_the_text()
    {
        await ImportAsync();
        var admin = await factory.CreateAdminClientAsync();

        var spark = await GetAsync<SpellDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/spells/reqs-ejemplo-chispa");
        Assert.Equal((true, false, Trigger), (spark.Concentration, spark.Ritual, spark.Trigger));
        var rite = await GetAsync<SpellDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/spells/reqs-ejemplo-rito");
        Assert.Equal((false, true), (rite.Concentration, rite.Ritual));
        var focus = await GetAsync<SpellDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/spells/reqs-ejemplo-foco");
        Assert.Equal((true, true), (focus.Concentration, focus.Ritual));

        var concentration = await GetAsync<JsonElement>(admin, "/api/v1/systems/dnd5e/catalog/spells?search=de%20ejemplo&concentration=true");
        var indexes = concentration.GetProperty("items").EnumerateArray().Select(i => i.GetProperty("index").GetString()).ToList();
        Assert.Contains("reqs-ejemplo-chispa", indexes);
        Assert.Contains("reqs-ejemplo-foco", indexes);
        Assert.DoesNotContain("reqs-ejemplo-rito", indexes);
        var rituals = await GetAsync<JsonElement>(admin, "/api/v1/systems/dnd5e/catalog/spells?search=de%20ejemplo&ritual=true");
        var ritualIndexes = rituals.GetProperty("items").EnumerateArray().Select(i => i.GetProperty("index").GetString()).ToList();
        Assert.Contains("reqs-ejemplo-rito", ritualIndexes);
        Assert.DoesNotContain("reqs-ejemplo-chispa", ritualIndexes);
        var summary = concentration.GetProperty("items").EnumerateArray().Single(i => i.GetProperty("index").GetString() == "reqs-ejemplo-chispa");
        Assert.Equal(Trigger, summary.GetProperty("trigger").GetString());

        var fighter = await GetAsync<ClassDetailDto>(admin, "/api/v1/systems/dnd5e/catalog/classes/fighter");
        var reflex = fighter.Subclasses.Single(sc => sc.Index == Subclass).Levels.SelectMany(l => l.Features).Single(f => f.Index == "reqs-ejemplo-reflejo");
        Assert.Equal(Trigger, reflex.Trigger);
    }

    [Fact]
    public async Task A_feat_carries_its_trigger_and_requirements_on_the_sheet()
    {
        await ImportAsync();
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();
        var fighter = await LevelAsync(s, Subclass, 3, "Guerrero dotado");
        var plan = await PlanAsync(s.Player, fighter.Id);
        var asi = plan.Choices.Single(c => c.Kind == "AsiOrFeat");
        Assert.Equal(Trigger, asi.Options.Single(o => o.Index == "reqs-ejemplo-dote").Trigger);

        var after = await ApplyAsync(s.Player, fighter.Id, 6, new { key = asi.Key, selected = new { feat = "reqs-ejemplo-dote" } });
        var feat = Assert.Single(after.Feats, f => f.Index == "reqs-ejemplo-dote");
        Assert.Equal(Trigger, feat.Trigger);
        Assert.Equal(("Strength 13", RequirementStates.Met), (Assert.Single(feat.Requirements).Label, feat.Requirements[0].State));
    }

    [Theory]
    [InlineData("spells", 0)]
    [InlineData("feats", 0)]
    [InlineData("optionSets", 0)]
    public async Task A_trigger_longer_than_160_characters_or_on_two_lines_is_rejected(string section, int index)
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = Renamed($"reqs-largo-{section.ToLowerInvariant()}");
        var element = section == "optionSets" ? pack[section]![index]!["options"]![0]! : pack[section]![index]!;
        element["trigger"] = new string('a', 161);

        var errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains(".trigger:", StringComparison.Ordinal) && e.Contains("160", StringComparison.Ordinal));

        element["trigger"] = "Primera línea\nSegunda línea";
        errors = await ImportErrorsAsync(admin, pack);
        Assert.Contains(errors, e => e.Contains(".trigger:", StringComparison.Ordinal) && e.Contains("single line", StringComparison.Ordinal));
    }
}
