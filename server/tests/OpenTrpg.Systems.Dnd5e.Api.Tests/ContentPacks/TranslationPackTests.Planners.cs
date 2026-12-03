using System.Net;
using System.Net.Http.Json;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    private static readonly object FighterScores = new { str = 15, dex = 13, con = 14, @int = 10, wis = 12, cha = 8 };

    [Fact]
    public async Task Planners_and_optional_rule_parameters_answer_in_the_request_language_with_original_names()
    {
        var admin = await ImportedAsync();
        await ImportAsync(admin, TranslationPlannerPacks.Content());
        await ImportAsync(admin, TranslationPlannerPacks.Translation());
        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(TranslationPlannerPacks.ContentId, TranslationPlannerPacks.TranslationId);
        foreach (var client in new[] { s.Player.Client, s.Dm.Client })
        {
            client.DefaultRequestHeaders.AcceptLanguage.ParseAdd("es");
        }

        var novice = await ContentPackCreationTests.DraftAsync(s, "fighter", 1, FighterScores);
        await ContentPackCreationTests.GrantAsync(s, novice.Id);
        var second = await ContentPackCreationTests.PlanAsync(s.Player, novice.Id, "fighter");
        var mark = second.Choices.SelectMany(c => c.Options).Single(o => o.Index == "umbra-mark-dusk");
        Assert.Equal(("Marca del ocaso", "Dusk Mark"), (mark.Name, mark.OriginalName));
        var surge = second.AutomaticFeatures.Single(f => f.Feature.Index == "action-surge-1-use").Feature;
        Assert.Equal("Oleada de acción", surge.Name);
        Assert.StartsWith("Action Surge", surge.OriginalName);
        Assert.Contains(second.NewFeatures, f => f is { Name: "Oleada de acción", OriginalName: not null });

        var veteran = await ContentPackCreationTests.DraftAsync(s, "fighter", 3, FighterScores, subclass: "champion");
        await ContentPackCreationTests.GrantAsync(s, veteran.Id);
        var fourth = await ContentPackCreationTests.PlanAsync(s.Player, veteran.Id, "fighter");
        var steady = fourth.Choices.SelectMany(c => c.Options).First(o => o.Index == "umbra-steady");
        Assert.Equal(("Pulso firme", "Steady Hand", "Obtienes concentración."), (steady.Name, steady.OriginalName, steady.Description[0]));
        await ContentPackCreationTests.ApplyAsync(s.Player, veteran.Id, new
        {
            classIndex = "fighter",
            hitPointsRolled = 6,
            choices = new object[] { new { key = "asi", selected = new { feat = "umbra-steady", ability = "con" } } },
        });
        var chosen = (await s.Player.GetCharacterAsync(veteran.Id)).Choices.Single(c => c.Key == "asi" && c.Feat is not null).Feat!;
        Assert.Equal(("umbra-steady", "Pulso firme"), (chosen.Index, chosen.Name));
        var retraining = await s.Dm.Client.GetFromJsonAsync<RetrainingDto>($"{ItemTestHelpers.Dnd5eCharacterUrl(veteran.Id)}/retraining");
        var retrain = retraining!.Choices.SelectMany(c => c.Feats).Single(f => f.Index == "umbra-steady");
        Assert.Equal(("Pulso firme", "Steady Hand"), (retrain.Name, retrain.OriginalName));

        var rules = await s.Player.Client.GetFromJsonAsync<CampaignRulesDto>($"/api/v1/systems/dnd5e/campaigns/{s.CampaignId}/rules");
        Assert.Equal("Tope", rules!.OptionalRules.Single(r => r.Index == "umbra-inspiration").Parameters[0].Name);
    }
}
