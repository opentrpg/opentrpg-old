using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task OptionSetChoiceAsync(CampaignScenario s)
    {
        var found = SrdSubclasses()
            .Select(x => (x.ClassIndex, x.Subclass, Choice: Objects(x.Subclass["levelChoices"]).FirstOrDefault(c => Int(c, "level") == 3 && Str(c, "kind") == "OptionSet")))
            .FirstOrDefault(x => x.Choice is not null);
        if (found.Choice is not null)
        {
            await SubclassChoiceAsync(s, found.ClassIndex, found.Subclass, found.Choice);
        }
    }

    private async Task OptionCostAsync(CampaignScenario s)
    {
        var found = SrdSubclasses()
            .SelectMany(x => Objects(x.Subclass["levelChoices"]).Select(c => (x.ClassIndex, x.Subclass, Choice: c)))
            .FirstOrDefault(x => Str(x.Choice, "kind") == "OptionSet" && ChoiceOptions(x.Choice).Any(o => o["cost"] is not null));
        if (found.Choice is not null)
        {
            await SubclassChoiceAsync(s, found.ClassIndex, found.Subclass, found.Choice);
        }
    }

    private IEnumerable<JsonObject> ChoiceOptions(JsonObject choice)
    {
        var from = Strings(choice["from"]);
        return from.Count > 0 ? from.Select(PackOption).OfType<JsonObject>() : SetOptions(Str(choice, "setId"));
    }

    private async Task SubclassChoiceAsync(CampaignScenario s, string classIndex, JsonObject subclass, JsonObject choice)
    {
        var level = Int(choice, "level");
        var subclassIndex = Str(subclass, "index")!;
        var subclassLevel = SubclassLevel(classIndex);
        if (level < 2 || level < subclassLevel)
        {
            return;
        }

        var hero = await ActiveAsync(s, classIndex, level > subclassLevel ? subclassIndex : null, level - 1);
        var plan = await PlanAsync(s.Player, hero.Id);
        AssertPlanShape(plan, subclassIndex);
        if (level == subclassLevel)
        {
            Assert.Contains(Assert.Single(plan.Choices, c => c.Kind == "Subclass").Options, o => o.Index == subclassIndex);
        }

        var planned = Assert.Single(plan.Choices, c => c.Key == Str(choice, "key") && c.SubclassIndex == subclassIndex);
        Assert.Equal(Int(choice, "choose"), planned.Required);
        var declared = ChoiceOptions(choice).ToList();
        var closed = Strings(choice["from"]).Count > 0 || (Str(choice, "setId") ?? string.Empty).StartsWith($"{PackId}-", StringComparison.Ordinal);
        if (closed && choice["alsoFrom"] is null)
        {
            Assert.Equal(declared.Count, planned.Options.Count);
        }

        foreach (var option in declared.Where(o => o["cost"] is JsonObject))
        {
            var offered = Assert.Single(planned.Options, o => o.Index == Str(option, "index"));
            Assert.Equal((Str(option["cost"], "resource"), Int(option["cost"], "amount")), (offered.Cost?.Resource, offered.Cost?.Amount ?? 0));
        }

        Assert.All(Objects(subclass["levelChoices"]).Where(c => Int(c, "level") == level),
            other => Assert.Contains(plan.Choices, c => c.Key == Str(other, "key") && c.SubclassIndex == subclassIndex));
        Assert.All(ClassChoices(classIndex, level), own => Assert.Contains(plan.Choices, c => c.Key == Str(own, "key")));

        var sheet = await ApplyAsync(s.Player, hero.Id, new { hitPointsRolled = 5, choices = FirstAnswers(plan, subclassIndex) });
        Assert.Equal(subclassIndex, sheet.Classes.Single(c => c.ClassIndex == classIndex).SubclassIndex);
        AssertResources(sheet, subclass, level);
        foreach (var tool in plan.Choices.Where(c => c.Kind == "Tool" && c.Required > 0 && c.SubclassIndex is null))
        {
            Assert.All(tool.Options.Where(o => o.Eligible).Take(tool.Required),
                o => Assert.Contains(sheet.Proficiencies, p => p.Type == "Tool" && p.Key == o.Index));
        }
    }

    private async Task FeatsAsync(CampaignScenario s)
    {
        var feats = Feats().Where(f => !Flag(f, "creationOnly") && !Flag(f, "starter")).ToList();
        if (feats.Count == 0)
        {
            return;
        }

        var hero = await ActiveAsync(s, "fighter", "champion", 3);
        var asi = Assert.Single((await PlanAsync(s.Player, hero.Id)).Choices, c => c.Kind == "AsiOrFeat");
        var indexes = feats.Select(f => Str(f, "index")).ToHashSet(StringComparer.Ordinal);
        var offered = asi.Options.Where(o => indexes.Contains(o.Index)).ToDictionary(o => o.Index, StringComparer.Ordinal);
        Assert.Equal(indexes.Count, offered.Count);
        foreach (var feat in feats)
        {
            var option = offered[Str(feat, "index")!];
            Assert.True(feat["description"] is not JsonArray { Count: > 0 } || option.Description.Count > 0, $"{option.Index} has no description.");
            Assert.True(feat["prerequisites"] is not null || option.Eligible, $"{option.Index}: {option.Reason}");
        }

        var initiative = feats.SelectMany(f => Objects(f["modifiers"]).Select(m => (Feat: f, Modifier: m)))
            .FirstOrDefault(x => Str(x.Modifier, "kind") == "InitiativeBonus" && x.Modifier["condition"] is null);
        if (initiative.Feat is not null)
        {
            var preview = offered[Str(initiative.Feat, "index")!].EffectsPreview;
            Assert.Contains(preview, e => e.Field == "initiative" && e.Value == Int(initiative.Modifier, "value"));
        }
    }
}
