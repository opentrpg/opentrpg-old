using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class ContentPackOptionSetsTests(ContentPackApiFactory factory) : IClassFixture<ContentPackApiFactory>
{
    [Fact]
    public async Task An_option_sets_pack_adds_a_feat_and_a_subclass_whose_level_3_choice_and_grants_apply_on_level_up()
    {
        var admin = await factory.CreateAdminClientAsync();
        var result = await ImportAsync(admin, Example());

        Assert.Equal((1, 3, 1, 1), (result.Counts["optionSets"], result.Counts["options"], result.Counts["levelChoices"], result.Counts["subclasses"]));

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync();

        var hero = await ActiveFighterAsync(s, level: 2);

        var plan = await PlanAsync(s.Player, hero.Id);
        var subclass = Assert.Single(plan.Choices, c => c.Kind == "Subclass");
        Assert.Contains(subclass.Options, o => o.Index == "tierras-ejemplo-guardia");
        Assert.Contains(subclass.Options, o => o.Index == "champion");
        var oath = Assert.Single(plan.Choices, c => c.Key == "juramento");
        Assert.Equal(("tierras-ejemplo-guardia", 1), (oath.SubclassIndex, oath.Required));
        Assert.Equal(["tierras-ejemplo-juramento-del-faro", "tierras-ejemplo-juramento-del-muro"], oath.Options.Select(o => o.Index).Order());
        Assert.Contains(plan.AutomaticFeatures, f => f.SubclassIndex == "tierras-ejemplo-guardia" && f.Feature.Name == "Juramento");

        var after = await ApplyAsync(s.Player, hero.Id, new
        {
            hitPointsRolled = 6,
            choices = new object[]
            {
                new { key = "subclass", selected = new[] { "tierras-ejemplo-guardia" } },
                new { key = "juramento", selected = new[] { "tierras-ejemplo-juramento-del-faro" } },
            },
        });

        Assert.Equal("tierras-ejemplo-guardia", after.Classes.Single().SubclassIndex);
        Assert.Contains(after.Proficiencies, p => p is { Type: "Skill", Key: "perception", Source: "Class" });
        Assert.Contains(after.Spells, sp => sp is { SpellIndex: "light", ClassIndex: "fighter", AlwaysPrepared: true });
        var flash = Assert.Single(after.Resources, r => r.Key == "tierras-ejemplo-destello");
        Assert.Equal(("Destello", 2, "LongRest", true), (flash.Name, flash.Max, flash.Recharge, flash.IsAuto));

        await GrantAsync(s, hero.Id);
        var asi = Assert.Single((await PlanAsync(s.Player, hero.Id)).Choices, c => c.Kind == "AsiOrFeat");
        var feat = Assert.Single(asi.Options, o => o.Index == "tierras-ejemplo-vigia-incansable");
        Assert.True(feat.Eligible);
        Assert.Equal(["wis"], feat.AbilityIncrease!.From);
        Assert.Equal(("initiative", 2), (feat.EffectsPreview.Single().Field, feat.EffectsPreview.Single().Value));

        var level4 = await ApplyAsync(s.Player, hero.Id, new
        {
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "tierras-ejemplo-vigia-incansable" } } },
        });

        Assert.Equal(14, level4.Sheet.Abilities["wis"].Score);
        Assert.Equal(1 + 2, level4.Sheet.Initiative);
        Assert.Contains(level4.Sheet.Breakdowns["initiative"].Parts, p => p is { Source: "feature", Label: "Vigía incansable (level 4)", Value: 2 });
        Assert.Equal(("tierras-ejemplo-vigia-incansable", "wis"), (level4.Choices.Last().Feat!.Index, level4.Choices.Last().Ability));
    }

    [Fact]
    public async Task Invalid_option_set_content_is_reported_with_its_path()
    {
        var admin = await factory.CreateAdminClientAsync();
        var pack = new
        {
            formatVersion = 1,
            id = "malo-ejemplo",
            name = "Malo",
            version = "1",
            optionSets = new object[]
            {
                new
                {
                    setId = "feats",
                    options = new object[]
                    {
                        new { index = "sin-prefijo", name = "X" },
                        new { index = "malo-ejemplo-y", name = "Y", modifiers = new[] { new { kind = "ArmorClassBonus", value = 1, condition = "bajoLaLluvia" } } },
                    },
                },
            },
            classes = new object[]
            {
                new
                {
                    extends = "fighter",
                    levelChoices = new object[]
                    {
                        new { level = 3, key = "algo", name = "Algo", kind = "OptionSet", setId = "malo-ejemplo-no-existe", choose = 1 },
                        new { level = 4, key = "asi", name = "Repetida", kind = "AsiOrFeat", choose = 1 },
                    },
                },
            },
        };

        var errors = await ImportErrorsAsync(admin, JsonSerializer.Serialize(pack));

        Assert.Contains(errors, e => e.StartsWith("optionSets[0].options[0].index:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("optionSets[0].options[1].modifiers[0].condition:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[0].setId:", StringComparison.Ordinal));
        Assert.Contains(errors, e => e.StartsWith("classes[0].levelChoices[1]:", StringComparison.Ordinal) && e.Contains("srd", StringComparison.Ordinal));

        var missing = await ImportErrorsAsync(admin, JsonSerializer.Serialize(new { id = "viejo-ejemplo", name = "Viejo", version = "1", optionSets = Array.Empty<object>() }));
        Assert.Contains(missing, e => e.StartsWith("formatVersion:", StringComparison.Ordinal));

        foreach (var unsupported in new[] { 0, 2, 3 })
        {
            var rejected = await ImportErrorsAsync(admin, JsonSerializer.Serialize(new { formatVersion = unsupported, id = "viejo-ejemplo", name = "Viejo", version = "1" }));
            Assert.Contains(rejected, e => e == "formatVersion: Unsupported format version; only 1 is supported (convert the pack to the current format).");
        }
    }
}
