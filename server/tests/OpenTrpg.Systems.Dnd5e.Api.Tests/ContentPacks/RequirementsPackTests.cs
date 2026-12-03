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

/// <summary>Own database: the pack adds options with every kind of prerequisite, triggers and spells to normalize.</summary>
public sealed class RequirementsPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

/// <summary>
/// Phase 38: each prerequisite of the 5e module becomes a requirement of the core contract with the right state, a
/// narrative <c>prerequisitesText</c> is judged by the DM, the triggers travel in one line and the concentration and the
/// ritual are normalized whichever way the pack writes them. A fictitious pack.
/// </summary>
public class RequirementsPackTests(RequirementsPackApiFactory factory) : IClassFixture<RequirementsPackApiFactory>
{
    private const string PacksUrl = "/api/v1/admin/content-packs";
    private const string Set = "reqs-ejemplo-maniobras";
    private const string Subclass = "reqs-ejemplo-camino";
    private const string Trigger = "Cuando una criatura que ves te impacta";

    private static object Opt(string index, object? prerequisites = null, string? text = null, string? trigger = null) => new Dictionary<string, object?>
    {
        ["index"] = $"reqs-ejemplo-{index}",
        ["name"] = $"Maniobra {index}",
        ["description"] = new[] { "Texto de ejemplo." },
        ["prerequisites"] = prerequisites,
        ["prerequisitesText"] = text,
        ["trigger"] = trigger,
    }.Where(p => p.Value is not null).ToDictionary();

    private static JsonObject Pack() => JsonSerializer.SerializeToNode(new
    {
        formatVersion = 3,
        id = "reqs-ejemplo",
        name = "Requisitos de Ejemplo",
        version = "1.0.0",
        optionSets = new object[]
        {
            new
            {
                setId = Set,
                name = "Maniobras de ejemplo",
                options = new[]
                {
                    Opt("libre", trigger: Trigger),
                    Opt("nivel", new { minLevel = 5 }),
                    Opt("fuerza", new { abilities = new { str = 13 } }),
                    Opt("alterna", new { anyOf = new object[] { new { abilities = new { @int = 16 } }, new { abilities = new { wis = 16 } } } }),
                    Opt("alterna-no", new { anyOf = new object[] { new { abilities = new { @int = 18 } }, new { abilities = new { cha = 18 } } } }),
                    Opt("cadena", new { options = new[] { "reqs-ejemplo-libre" } }),
                    Opt("raza", new { races = new[] { "elf" } }),
                    Opt("arcana", new { spellcasting = true }),
                    Opt("pesada", new { proficiency = new { armor = new[] { "heavy" } } }),
                    Opt("lanzador", new { classFeature = "spellcasting" }),
                    Opt("senda", new { subclasses = new[] { Subclass } }),
                    Opt("narrativa", text: "Prerequisite: haber cruzado el mar de ejemplo."),
                },
            },
        },
        feats = new object[]
        {
            new { index = "reqs-ejemplo-dote", name = "Dote de ejemplo", description = new[] { "Texto de ejemplo." }, trigger = Trigger, prerequisites = new { abilities = new { str = 13 } } },
        },
        spells = new object[]
        {
            new
            {
                index = "reqs-ejemplo-chispa", name = "Chispa de ejemplo", level = 1, school = "evocation",
                castingTime = "1 reaction", range = "60 feet", duration = "Concentration, up to 1 minute",
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" }, trigger = Trigger,
            },
            new
            {
                index = "reqs-ejemplo-rito", name = "Rito de ejemplo", level = 1, school = "divination",
                castingTime = "10 minutes (ritual)", range = "Self", duration = "1 hour",
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" },
            },
            new
            {
                index = "reqs-ejemplo-foco", name = "Foco de ejemplo", level = 1, school = "abjuration",
                castingTime = "1 action", range = "Self", duration = "1 minute", concentration = true, ritual = true,
                components = new[] { "V" }, description = new[] { "Texto de ejemplo." }, classes = new[] { "wizard" },
            },
        },
        classes = new object[]
        {
            new
            {
                extends = "fighter",
                levelChoices = new object[]
                {
                    new { level = 3, key = "maniobra-ejemplo", name = "Maniobra", kind = "OptionSet", setId = Set, choose = 1 },
                },
                subclasses = new[]
                {
                    new
                    {
                        index = Subclass,
                        name = "Senda de Ejemplo",
                        description = new[] { "Texto de ejemplo." },
                        levels = new object[]
                        {
                            new { level = 3, features = new[] { new { index = "reqs-ejemplo-reflejo", name = "Reflejo de ejemplo", trigger = Trigger, description = new[] { "Texto de ejemplo." } } } },
                            new { level = 7, features = new[] { new { index = "reqs-ejemplo-maestria", name = "Maestría de ejemplo", description = new[] { "Texto de ejemplo." } } } },
                        },
                    },
                },
            },
        },
    })!.AsObject();

    private async Task ImportAsync()
    {
        var admin = await factory.CreateAdminClientAsync();
        if ((await admin.GetStringAsync(PacksUrl)).Contains("reqs-ejemplo", StringComparison.Ordinal))
        {
            return;
        }

        var import = await admin.PostAsync(PacksUrl, Json(Pack()));
        Assert.True(import.StatusCode == HttpStatusCode.Created, await import.Content.ReadAsStringAsync());
    }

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

        // anyOf: met by any alternative (Wisdom 16), unmet when none is.
        var anyOf = Only("alterna");
        Assert.Equal(("Intelligence 16 or Wisdom 16", RequirementStates.Met), (anyOf.Label, anyOf.State));
        var none = Only("alterna-no");
        Assert.Equal(RequirementStates.Unmet, none.State);
        Assert.Contains("you have 12", none.Reason, StringComparison.Ordinal);

        Assert.Equal((RequirementStates.Unmet, "You do not have it"), (Only("cadena").State, Only("cadena").Reason));
        Assert.Equal((RequirementStates.Unmet, "You have no race"), (Only("raza").State, Only("raza").Reason));
        Assert.Equal((RequirementStates.Unmet, "You cast no spells"), (Only("arcana").State, Only("arcana").Reason));
        // The sheet editor does not add the class proficiencies: the character has none.
        Assert.Equal(("Proficiency with armadura pesada", RequirementStates.Unmet, "You do not have it"), (Only("pesada").Label, Only("pesada").State, Only("pesada").Reason));
        Assert.Equal(RequirementStates.Unmet, Only("lanzador").State);
        Assert.Equal(("Subclass Senda de Ejemplo", RequirementStates.Unmet), (Only("senda").Label, Only("senda").State));

        // A prerequisite only in prose: the DM decides, and it does not make the option ineligible.
        var narrative = choice.Options.Single(o => o.Index == "reqs-ejemplo-narrativa");
        var judged = Assert.Single(narrative.Requirements);
        Assert.Equal(("Haber cruzado el mar de ejemplo.", RequirementStates.Judged, (string?)null), (judged.Label, judged.State, judged.Reason));
        Assert.True(narrative.Eligible);

        // The structured state agrees with the eligibility the wizard already used.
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

        // A feature of a level not reached yet is listed, not hidden, with what is missing.
        var mastery = Assert.Single(features, f => f.Index == "reqs-ejemplo-maestria");
        var level = Assert.Single(mastery.Requirements);
        Assert.Equal(("Nivel 7 de Fighter", RequirementStates.Unmet, "Tienes 3", "Senda de Ejemplo"), (level.Label, level.State, level.Reason, level.Source));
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
        Assert.Contains(errors, e => e.Contains(".trigger:", StringComparison.Ordinal) && e.Contains("una sola línea", StringComparison.Ordinal));
    }

    /// <summary>The pack with another id and indexes, so that it does not collide with the imported one.</summary>
    private static JsonObject Renamed(string id)
    {
        var text = Pack().ToJsonString().Replace("reqs-ejemplo", id, StringComparison.Ordinal);
        var pack = JsonNode.Parse(text)!.AsObject();
        pack["classes"]![0]!["levelChoices"]![0]!["key"] = $"maniobra-{id}";
        return pack;
    }

    private static StringContent Json(JsonNode pack) => new(pack.ToJsonString(), Encoding.UTF8, "application/json");

    private static async Task<List<string>> ImportErrorsAsync(HttpClient admin, JsonNode pack)
    {
        var response = await admin.PostAsync(PacksUrl, Json(pack));
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.BadRequest, body);
        using var document = JsonDocument.Parse(body);
        return document.RootElement.GetProperty("errors").EnumerateArray().Select(e => e.GetString()!).ToList();
    }

    private static async Task<T> GetAsync<T>(HttpClient client, string url)
    {
        var response = await client.GetAsync(url);
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<T>(JsonSerializerOptions.Web))!;
    }

    /// <summary>An active fighter at <paramref name="level"/> (Str 14, Wis 16, no race) with a level granted by the DM.</summary>
    private static async Task<CharacterDetailDto> LevelAsync(CampaignScenario s, string? subclass, int level, string name)
    {
        var hero = await s.Player.CreateCharacterAsync(s.CampaignId, name);
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(hero.Id)}/sheet", new
        {
            classes = new[] { new { classIndex = "fighter", subclassIndex = subclass, level } },
            baseAbilities = new { str = 14, dex = 14, con = 14, @int = 12, wis = 16, cha = 10 },
            applyRacialBonuses = false,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, await patch.Content.ReadAsStringAsync());
        Assert.Equal(HttpStatusCode.OK, (await s.Dm.ActivateAsync(hero.Id)).StatusCode);
        var granted = await s.Dm.Client.PostAsJsonAsync($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/party/grant-level", new { characterIds = new[] { hero.Id } });
        Assert.Equal(HttpStatusCode.OK, granted.StatusCode);
        return await s.Player.GetCharacterAsync(hero.Id);
    }

    private static async Task<LevelUpPlanDto> PlanAsync(SignedInUser actor, Guid id)
    {
        var response = await actor.Client.GetAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up");
        Assert.True(response.StatusCode == HttpStatusCode.OK, await response.Content.ReadAsStringAsync());
        return (await response.Content.ReadFromJsonAsync<LevelUpPlanDto>())!;
    }

    private static async Task<CharacterDetailDto> ApplyAsync(SignedInUser actor, Guid id, int hitPoints, params object[] choices)
    {
        var response = await actor.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new { hitPointsRolled = hitPoints, choices });
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.StatusCode == HttpStatusCode.OK, body);
        return JsonSerializer.Deserialize<CharacterDetailDto>(body, new JsonSerializerOptions(JsonSerializerDefaults.Web))!;
    }
}
