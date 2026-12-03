using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class TriggerRuleTests
{
    private const string Slot = """{"slotSpent":{"minLevel":2}}""";

    private const string Roll = """{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":{"byLevel":{"1":1,"14":2},"scale":"classLevel:nigromante-ejemplo"}}}}""";

    [Theory]
    [InlineData("""{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":1}}}""", true)]
    [InlineData(Roll, true)]
    [InlineData("""{"targetRoll":{"roll":"Attack","against":"Any","natural":{"max":19}}}""", true)]
    [InlineData("""{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":20}}}""", false)]
    [InlineData("""{"targetRoll":{"roll":"save","against":"Spell","natural":{"max":1}}}""", false)]
    [InlineData("""{"targetRoll":{"roll":"Save","natural":{"max":1}}}""", false)]
    [InlineData("""{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":{"byLevel":{"1":1},"scale":"characterLevel"}}}}""", false)]
    [InlineData("""{"targetRoll":{"roll":"Save","against":"Spell","natural":{"max":{"byLevel":{"25":1}}}}}""", false)]
    public void Target_roll_values_are_checked(string json, bool valid) =>
        Assert.Equal(valid, Parse(json) is not null);

    [Fact]
    public void A_target_roll_is_never_evaluated_and_resolves_its_table()
    {
        var condition = Parse(Roll)!;
        var value = TargetRollValue.Of(condition.Value)!;
        var variables = TestVariables.Level(15) with { ClassLevels = new Dictionary<string, int> { ["nigromante-ejemplo"] = 14 } };

        Assert.False(ConditionEvaluator.Holds(condition, ConditionContext.Empty));
        Assert.Equal(2, value.MaxAt(variables));
        Assert.Null(value.MaxAt(TestVariables.Level(15)));
        Assert.Equal("the target rolls a natural 1-2 on a saving throw against your spell", ConditionText.Describe(value.Resolved(2)));
        Assert.Equal("the target rolls a natural 1 up to a value by level on a saving throw against your spell", ConditionText.Describe(condition));
    }

    [Theory]
    [InlineData(Roll, true)]
    [InlineData("""{"all":[""" + Roll + """,{"shield":false}]}""", true)]
    [InlineData("""{"any":[""" + Roll + """,{"shield":false}]}""", false)]
    [InlineData("""{"all":[{"not":""" + Roll + """},{"shield":false}]}""", false)]
    [InlineData("""{"shield":false}""", false)]
    [InlineData(Slot, true)]
    [InlineData("""{"all":[""" + Slot + """,{"shield":false}]}""", true)]
    [InlineData("""{"all":[""" + Slot + """,""" + Roll + """]}""", false)]
    public void A_trigger_holds_one_event_at_its_top(string json, bool valid) =>
        Assert.Equal(valid, new TriggerRule(Parse(json)!, []).Split() is not null);

    [Theory]
    [InlineData(Slot, true)]
    [InlineData("""{"slotSpent":{"minLevel":9}}""", true)]
    [InlineData("""{"slotSpent":{"minLevel":0}}""", false)]
    [InlineData("""{"slotSpent":{"minLevel":10}}""", false)]
    [InlineData("""{"slotSpent":{}}""", false)]
    [InlineData("""{"slotSpent":{"minLevel":1,"maxLevel":3}}""", false)]
    public void Slot_spent_values_are_checked(string json, bool valid) =>
        Assert.Equal(valid, Parse(json) is not null);

    [Fact]
    public void A_slot_spent_event_is_never_evaluated_and_describes_its_level()
    {
        var condition = Parse(Slot)!;

        Assert.False(ConditionEvaluator.Holds(condition, ConditionContext.Empty));
        Assert.Equal("you spend a spell slot of level 2 or higher", ConditionText.Describe(condition));
    }

    [Fact]
    public void Triggers_round_trip_through_their_stored_json()
    {
        var rule = new TriggerRule(Parse(Roll)!, [new TriggerEffectRule(TriggerEffectKind.AutoFail), new TriggerEffectRule(TriggerEffectKind.ExtraDamage, "2d6")]);

        var slot = new TriggerRule(Parse(Slot)!,
        [
            new TriggerEffectRule(TriggerEffectKind.RollTable) { Table = "sample-table", Expr = "1d20", Compare = new PanelCompare("<=", "1") },
            new TriggerEffectRule(TriggerEffectKind.RestoreResource) { Resource = "sample-tides", Amount = 2 },
        ]);

        Assert.Equal([rule, slot], TriggerRule.ParseList(TriggerRule.ToJson([rule, slot])));
        Assert.Empty(TriggerRule.ParseList("[{\"when\":{\"raining\":true},\"effects\":[{\"kind\":\"AutoFail\"}]}]"));
    }

    private static Condition? Parse(string json)
    {
        using var document = JsonDocument.Parse(json);
        return ConditionParser.TryParse(document.RootElement);
    }
}
