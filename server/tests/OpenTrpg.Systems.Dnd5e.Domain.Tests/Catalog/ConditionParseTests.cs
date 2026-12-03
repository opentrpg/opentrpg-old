using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class ConditionParseTests
{
    [Theory]
    [InlineData("""{"armor":"None"}""")]
    [InlineData("""{"all":[{"armor":"None"},{"shield":false}]}""")]
    [InlineData("""{"not":{"armor":"None"}}""")]
    [InlineData("""{"all":[{"attackWith":"Weapon"},{"attackRange":"Ranged"}]}""")]
    [InlineData("""{"all":[{"attackWith":"Weapon"},{"attackRange":"Melee"},{"grip":"OneHanded"},{"otherWeapon":false}]}""")]
    [InlineData("""{"all":[{"attackRange":"Melee"},{"grip":"TwoHanded"}]}""")]
    [InlineData("""{"weaponProperty":"firearm"}""")]
    [InlineData("""{"cantrip":true}""")]
    [InlineData("""{"all":[{"attackRange":"Melee"},{"attackAbility":"str"}]}""")]
    [InlineData("""{"armor":["None","Light"]}""")]
    [InlineData("""{"any":[{"state":"furia-ejemplo"},{"hasCondition":"poisoned"}]}""")]
    [InlineData("""{"resource":{"key":"ki","min":1}}""")]
    [InlineData("""{"all":[{"weaponCategory":"Martial"},{"not":{"offHand":true}}]}""")]
    public void Valid_conditions_parse_and_write_back_the_same_json(string json)
    {
        var condition = Parse(json, out var issues);

        Assert.Empty(issues);
        Assert.Equal(json, condition!.ToJson());
        Assert.Equal(condition, ConditionParser.FromJson(condition.ToJson()));
    }

    [Theory]
    [InlineData("\"noArmor\"", "", ConditionIssueKind.OneKey)]
    [InlineData("""{"armor":"None","shield":true}""", "", ConditionIssueKind.OneKey)]
    [InlineData("""{"raining":true}""", ".raining", ConditionIssueKind.Unknown)]
    [InlineData("""{"all":[{"armor":"None"}]}""", ".all", ConditionIssueKind.Entries)]
    [InlineData("""{"any":[{"shield":true},{"bajoLaLluvia":1}]}""", ".any[1].bajoLaLluvia", ConditionIssueKind.Unknown)]
    [InlineData("""{"attackRange":"melee"}""", ".attackRange", ConditionIssueKind.Value)]
    [InlineData("""{"armor":["Light","Light"]}""", ".armor", ConditionIssueKind.Value)]
    [InlineData("""{"armor":"Cuero Duro"}""", ".armor", ConditionIssueKind.Value)]
    [InlineData("""{"offHand":false}""", ".offHand", ConditionIssueKind.Value)]
    [InlineData("""{"resource":{"key":"ki"}}""", ".resource", ConditionIssueKind.Value)]
    [InlineData("""{"resource":{"key":"ki","min":3,"max":2}}""", ".resource", ConditionIssueKind.Value)]
    [InlineData("""{"attackAbility":"luck"}""", ".attackAbility", ConditionIssueKind.Value)]
    public void Invalid_conditions_report_the_path_and_the_kind(string json, string path, ConditionIssueKind kind)
    {
        Assert.Null(Parse(json, out var issues));

        Assert.Contains(issues, i => i.Path == path && i.Kind == kind);
    }

    [Fact]
    public void Depth_and_size_are_limited()
    {
        var deep = """{"not":{"not":{"not":{"not":{"shield":true}}}}}""";
        var many = $$"""{"any":[{"all":[{{string.Join(",", Enumerable.Repeat("""{"shield":true}""", 7))}}]},{"all":[{{string.Join(",", Enumerable.Repeat("""{"shield":false}""", 6))}}]}]}""";

        Assert.NotNull(Parse("""{"not":{"not":{"not":{"shield":true}}}}""", out _));
        Assert.Null(Parse(deep, out var depth));
        Assert.Contains(depth, i => i.Kind == ConditionIssueKind.Depth);
        Assert.Null(Parse(many, out var size));
        Assert.Contains(size, i => i.Kind == ConditionIssueKind.Size);
    }

    [Fact]
    public void Panel_state_modifiers_round_trip_their_condition_through_json()
    {
        var modifier = new PanelStateModifier(PanelStateModifier.DamageBonus, new PanelValue(null, "2"),
            Condition.All(Condition.Of(ConditionAtoms.AttackRangeKey, "Melee"), Condition.Of(ConditionAtoms.AttackAbilityKey, "str")));

        var json = JsonSerializer.Serialize(modifier, new JsonSerializerOptions(JsonSerializerDefaults.Web));
        var back = JsonSerializer.Deserialize<PanelStateModifier>(json, new JsonSerializerOptions(JsonSerializerDefaults.Web));

        Assert.Contains("\"condition\":{\"all\":[{\"attackRange\":\"Melee\"},{\"attackAbility\":\"str\"}]}", json, StringComparison.Ordinal);
        Assert.Equal(modifier.Condition, back!.Condition);
    }

    [Fact]
    public void Stored_modifiers_with_an_unreadable_condition_are_dropped()
    {
        var modifiers = LevelChoiceJson.ParseModifiers(
            """[{"kind":"ArmorClassBonus","value":1,"condition":"wearingArmor"},{"kind":"ArmorClassBonus","value":2,"condition":{"shield":true}}]""");

        var kept = Assert.Single(modifiers);
        Assert.Equal((2, """{"shield":true}"""), (kept.Value, kept.Condition!.ToJson()));
    }

    [Fact]
    public void The_registry_is_open_and_refuses_taken_keys()
    {
        var atom = new ConditionAtom("pruebaRegistroAbierto", ConditionScope.Sheet)
        {
            Label = () => "Prueba",
            Parse = ConditionValues.True,
            Evaluate = (_, c) => c.Extras.ContainsKey("prueba"),
            Describe = (_, _) => "prueba",
            Schema = ConditionValues.TrueSchema,
        };

        ConditionAtoms.Register(atom);

        var condition = Parse("""{"pruebaRegistroAbierto":true}""", out _);
        Assert.True(ConditionEvaluator.Holds(condition, new ConditionContext { Extras = new Dictionary<string, object> { ["prueba"] = 1 } }));
        Assert.False(ConditionEvaluator.Holds(condition, ConditionContext.Empty));
        Assert.Throws<InvalidOperationException>(() => ConditionAtoms.Register(atom));
        Assert.Throws<InvalidOperationException>(() => ConditionAtoms.Register(atom with { Key = Condition.AllKey }));
    }

    private static Condition? Parse(string json, out IReadOnlyList<ConditionIssue> issues)
    {
        using var document = JsonDocument.Parse(json);
        return ConditionParser.Parse(document.RootElement, out issues);
    }
}
