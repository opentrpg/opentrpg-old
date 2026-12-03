using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class CounterTests
{
    private const string Key = "furia-ejemplo";

    private static readonly FeatureDefinition Fury = new()
    {
        Index = "pack-fury",
        Name = "Furia de ejemplo",
        ClassIndex = "barbarian",
        Level = 1,
        ModifiersJson = """[{"kind":"AttacksPerAction","target":null,"value":3,"condition":{"counter":{"key":"furia-ejemplo","min":51}}}]""",
        CountersJson = """
            {"counters":[{"key":"furia-ejemplo","name":"Reserva de ejemplo","max":"100","sources":["DamageTaken","DamageDealt"],
              "reset":{"on":["Scene"],"idleRounds":10},
              "thresholds":[
                {"at":10,"until":50,"label":"Despertar","modifiers":[{"kind":"DamageBonus","target":null,"value":2}],
                 "grants":{"naturalWeapons":[{"name":"Garras de ejemplo","damage":"1d6","damageType":"slashing"}]}},
                {"at":20,"modifiers":[{"kind":"DamageResistance","target":"bludgeoning"}]},
                {"at":50,"label":"Cumbre","modifiers":[{"kind":"DamageBonus","target":null,"value":3}]}]}],
             "counterSources":[{"counter":"furia-ejemplo","on":"DamagePrevented"}]}
            """,
    };

    private static CharacterSheet SheetOf(Dnd5eCharacter character)
    {
        var (counters, sources) = ChoiceEffects.FeatureCounters(character, [Fury]);
        var choices = ChoiceEffects.None with
        {
            Modifiers = ChoiceEffects.FeatureModifiers(character, [Fury]),
            Counters = counters,
            CounterSources = sources,
        };
        return SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, choices));
    }

    private static Dnd5eCharacter Barbarian() => NewCharacter(Scores(str: 16), [new ClassEntry("barbarian", null, 3)]);

    [Fact]
    public void The_sheet_lists_the_counter_with_its_sources_max_and_rows()
    {
        var sheet = SheetOf(Barbarian());

        var counter = Assert.Single(sheet.Counters);
        Assert.Equal((Key, "Reserva de ejemplo", 0, 100), (counter.Key, counter.Name, counter.Value, counter.Max));
        Assert.Equal([CounterEventKind.DamageTaken, CounterEventKind.DamageDealt, CounterEventKind.DamagePrevented], counter.Sources);
        Assert.Equal(10, counter.Reset.IdleRounds);
        Assert.Equal([RechargeKind.Scene], counter.Reset.On);
        Assert.All(counter.Thresholds, t => Assert.False(t.Active));
        Assert.Empty(sheet.NaturalWeapons);
    }

    [Fact]
    public void Rows_stack_or_replace_and_feed_modifiers_traits_and_conditions()
    {
        var character = Barbarian();
        var counter = Assert.Single(SheetOf(character).Counters);

        character.AddToCounter(counter, 25, null, Now);
        var middle = SheetOf(character);
        character.AddToCounter(counter, 30, null, Now);
        var top = SheetOf(character);

        Assert.Equal([true, true, false], middle.Counters[0].Thresholds.Select(t => t.Active));
        Assert.Contains(middle.FeatureModifiers, m => (m.Label, m.Kind, m.Value) == ("Reserva de ejemplo: Despertar", ItemModifierKind.DamageBonus, 2));
        Assert.Contains(middle.NaturalWeapons, n => n.Weapon.Name == "Garras de ejemplo" && n.Label == "Reserva de ejemplo: Despertar");
        Assert.Contains(middle.Resistances, r => (r.DamageType, r.Label) == ("bludgeoning", "Reserva de ejemplo (20+)"));
        Assert.Equal(1, middle.AttacksPerAction);
        Assert.Equal([false, true, true], top.Counters[0].Thresholds.Select(t => t.Active));
        Assert.DoesNotContain(top.NaturalWeapons, n => n.Weapon.Name == "Garras de ejemplo");
        Assert.Contains(top.FeatureModifiers, m => (m.Label, m.Value) == ("Reserva de ejemplo: Cumbre", 3));
        Assert.Equal(55, top.Counters[0].Value);
        Assert.Equal(3, top.AttacksPerAction);
    }

    [Fact]
    public void Values_stay_within_the_maximum_and_manual_values_are_checked()
    {
        var character = Barbarian();
        var counter = Assert.Single(SheetOf(character).Counters);

        Assert.Equal(100, character.AddToCounter(counter, 150, 2, Now));
        Assert.Throws<DomainException>(() => character.SetCounter(counter, 101, null, Now));
        Assert.Throws<DomainException>(() => character.SetCounter(counter, -1, null, Now));
        Assert.Equal(40, character.SetCounter(counter, 40, null, Now));
        Assert.Equal(40, character.CounterValue(Key));
        Assert.Equal(0, character.CounterValue("otro-ejemplo"));
    }

    [Fact]
    public void Idle_rounds_rests_and_scenes_reset_the_counter()
    {
        var character = Barbarian();
        var counter = Assert.Single(SheetOf(character).Counters);
        character.AddToCounter(counter, 12, 3, Now);

        Assert.False(character.ResetIdleCounters(12, Now));
        Assert.True(character.ResetIdleCounters(13, Now));
        Assert.Equal(0, character.CounterValue(Key));

        character.AddToCounter(counter, 12, 2, Now);
        character.ForgetCounterRounds(Now);
        Assert.False(character.ResetIdleCounters(10, Now));
        Assert.True(character.ResetIdleCounters(11, Now));

        character.AddToCounter(counter, 7, null, Now);
        Assert.Equal(0, character.Recharge(RechargeScopes.TurnStart, Now));
        Assert.Equal(7, character.CounterValue(Key));
        Assert.Equal(1, character.Recharge(RechargeScopes.ShortRest, Now));
        Assert.Equal(0, character.CounterValue(Key));
    }

    [Fact]
    public void Counter_values_are_a_formula_name_and_a_scale()
    {
        var character = Barbarian();
        var counter = Assert.Single(SheetOf(character).Counters);
        character.AddToCounter(counter, 33, null, Now);

        Assert.True(ScaleVariables.IsValid("counter:furia-ejemplo"));
        Assert.False(ScaleVariables.IsValid("counter:Furia"));
        Assert.Equal(33, ScaleVariables.Value("counter:furia-ejemplo", SheetVariables.FromCharacter(character)));
        Assert.NotNull(ResourceFormulas.Parse("counter:furia-ejemplo/10"));
        Assert.Equal("while furia-ejemplo is at least 51", ConditionText.Describe(Fury.Modifiers[0].Condition));
    }

    [Fact]
    public void Counter_sets_round_trip_through_their_stored_json()
    {
        var set = Fury.Counters;

        var again = CounterSet.Parse(set.ToJson());

        Assert.Equal(set.Counters[0].Thresholds, again.Counters[0].Thresholds);
        Assert.Equal(set.Sources, again.Sources);
        Assert.Equal([CounterEventKind.DamageTaken, CounterEventKind.DamageDealt], again.Counters[0].Sources);
        Assert.Same(CounterSet.Empty, CounterSet.Parse("not json"));
    }
}
