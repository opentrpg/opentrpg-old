using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class CounterActionTests
{
    private const string Counter = "impetu-ejemplo";

    private static readonly FeatureDefinition Reserve = new()
    {
        Index = "pack-impetu",
        Name = "Ímpetu de ejemplo",
        ClassIndex = "fighter",
        Level = 1,
        CountersJson = """
            {"counters":[{"key":"impetu-ejemplo","name":"Ímpetu","max":"30","sources":["DamageTaken"],"reset":{"on":[]},"thresholds":[{"at":10}]}]}
            """,
    };

    private static readonly OptionDefinition Feat = new()
    {
        Index = "pack-arrebato",
        SetId = OptionSets.Feats,
        Name = "Arrebato de ejemplo",
        CountersJson = """
            {"counterActions":[
              {"key":"arrebato-ejemplo","name":"Arrebato","counter":"impetu-ejemplo","add":"4d6","timing":"BonusAction","uses":{"max":"prof","recharge":"ShortRest"}},
              {"key":"huerfano-ejemplo","name":"Huérfano","counter":"otro-ejemplo","add":"1"}]}
            """,
    };

    private static Dnd5eCharacter Fighter()
    {
        var character = NewCharacter(Scores(str: 16), [new ClassEntry("fighter", null, 4)]);
        character.RecordChoice(4, "fighter", "asi", new ChoiceSelection
        {
            Kind = "AsiOrFeat",
            Name = "ASI",
            SetId = OptionSets.Feats,
            Feat = new ChoiceItem(Feat.Index, Feat.Name),
        }, Now);
        return character;
    }

    private static CharacterSheet SheetOf(Dnd5eCharacter character)
    {
        var built = ChoiceEffects.Build(character, i => i == Feat.Index ? Feat : null);
        var (counters, sources) = ChoiceEffects.FeatureCounters(character, [Reserve]);
        var choices = built with { Counters = [.. built.Counters, .. counters], CounterSources = [.. built.CounterSources, .. sources] };
        return SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, choices));
    }

    [Fact]
    public void Actions_round_trip_through_the_stored_json()
    {
        var set = CounterSet.Parse(Feat.CountersJson);
        var again = CounterSet.Parse(set.ToJson());

        var action = again.Actions[0];
        Assert.Equal(("arrebato-ejemplo", "Arrebato", Counter, "4d6"), (action.Key, action.Name, action.Counter, action.Add));
        Assert.Equal(CounterActionTiming.BonusAction, action.Timing);
        Assert.Equal(("prof", RechargeKind.ShortRest), (action.Uses!.Max, action.Uses.Recharge));
        Assert.Null(again.Actions[1].Timing);
        Assert.Empty(again.Counters);
    }

    [Fact]
    public void A_feat_action_on_a_held_counter_reaches_the_sheet_and_its_uses_become_a_resource()
    {
        var character = Fighter();

        var sheet = SheetOf(character);
        character.SyncAutoResources(sheet.ChoiceResources);

        var action = Assert.Single(sheet.CounterActions);
        Assert.Equal(("arrebato-ejemplo", Counter, CounterActionTiming.BonusAction, "counterAction.arrebato-ejemplo"), (action.Key, action.Counter, action.Timing, action.ResourceKey));
        var resource = Assert.Single(character.Resources, r => r.Key == action.ResourceKey);
        Assert.Equal((2, RechargeKind.ShortRest, true), (resource.Max, resource.Recharge, resource.IsAuto));
        var template = Assert.Single(sheet.ChoiceResources, t => t.Key == action.ResourceKey);
        Assert.Equal((ResourceSourceKinds.CounterAction, "arrebato-ejemplo"), (template.SourceKind, template.SourceIndex));
    }

    [Fact]
    public void Adding_stops_at_the_counter_maximum()
    {
        var character = Fighter();
        var counter = Assert.Single(SheetOf(character).Counters);

        Assert.Equal(24, character.AddToCounter(counter, 24, null, Now));
        Assert.Equal(30, character.AddToCounter(counter, 24, null, Now));
    }
}
