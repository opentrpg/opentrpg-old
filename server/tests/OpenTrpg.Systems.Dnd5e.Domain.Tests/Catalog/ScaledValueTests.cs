using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class ScaledValueTests
{
    private static readonly SheetVariables Hero = TestVariables.Level(9, 4) with
    {
        ClassLevels = new Dictionary<string, int> { ["fighter"] = 5, ["ranger"] = 4 },
        Score = a => a == "str" ? 17 : 10,
        Resource = key => key == "furia-ejemplo" ? 3 : 0,
    };

    [Theory]
    [InlineData("classLevel", true)]
    [InlineData("classLevel:ranger", true)]
    [InlineData("level", true)]
    [InlineData("prof", true)]
    [InlineData("score:str", true)]
    [InlineData("resource:furia-ejemplo", true)]
    [InlineData("score:luck", false)]
    [InlineData("characterLevel", false)]
    [InlineData("proficiencyBonus", false)]
    [InlineData("ability:str", false)]
    [InlineData("classLevel:", false)]
    [InlineData("rank", false)]
    [InlineData("counter:golpes", true)]
    [InlineData("counter:", false)]
    public void Only_known_variables_scale_a_table(string scale, bool valid) => Assert.Equal(valid, ScaleVariables.IsValid(scale));

    [Theory]
    [InlineData("classLevel:ranger", 12)]
    [InlineData("level", 13)]
    [InlineData("prof", 12)]
    [InlineData("score:str", 14)]
    [InlineData("resource:furia-ejemplo", 11)]
    public void A_table_reads_its_variable(string scale, int expected)
    {
        var table = new ScaledTable<int>(new Dictionary<int, int> { [1] = 10, [3] = 11, [4] = 12, [9] = 13, [17] = 14 }, scale);

        Assert.Equal(expected, table.At(Hero, ScaleVariables.ClassLevel)!.Value.Value);
        Assert.Equal((1, 20), ScaleVariables.KeyRange("classLevel:ranger"));
        Assert.Equal((0, 999), ScaleVariables.KeyRange(scale.StartsWith("score", StringComparison.Ordinal) ? scale : "prof"));
    }

    [Fact]
    public void Tables_without_scale_keep_their_default_variable()
    {
        var martial = new MartialArtsRule(new Dictionary<int, int> { [1] = 4, [5] = 6, [11] = 8 }, [], false);
        var named = martial with { Scale = "classLevel:ranger" };
        var breath = new BreathWeaponInfo("Aliento", "15 ft. cone", "dex", new Dictionary<int, string> { [1] = "2d6", [9] = "3d6" });

        Assert.Equal((6, 4), (martial.DieAt(Hero with { OwnerLevel = 5 }), named.DieAt(Hero with { OwnerLevel = 5 })));
        Assert.Equal(("3d6", "2d6"), (breath.DiceAt(Hero), (breath with { Scale = "classLevel:ranger" }).DiceAt(Hero)));
        Assert.Equal("4", new PanelValue(new Dictionary<int, string> { [1] = "2", [4] = "4" }, null) { Scale = "classLevel:ranger" }.At(Hero));
    }

    [Fact]
    public void Item_enhancement_and_companion_tables_keep_their_scale_when_stored()
    {
        var rule = ItemEnhancementRule.Parse(new ItemEnhancementRule(["mejoras-ejemplo"], new Dictionary<int, int> { [2] = 1, [4] = 2 }) { Scale = "classLevel:ranger" }.ToJson())!;
        var companion = CompanionRule.Parse(new CompanionRule
        {
            Group = new CompanionGroup { ChallengeBudget = new CompanionChallengeBudget(new Dictionary<int, double> { [1] = 0.25, [12] = 1 }, "prof") },
        }.ToJson())!;

        Assert.Equal(("classLevel:ranger", 2), (rule.Scale, rule.MaxPerItemAt(Hero)));
        Assert.Equal(("prof", 0.25), (companion.Group.ChallengeBudget!.Scale, companion.ChallengeBudgetAt(Hero)));
    }

    [Theory]
    [InlineData(null, 7, 7)]
    [InlineData("All", 7, 7)]
    [InlineData("Half", 7, 3)]
    [InlineData("Half", 1, 1)]
    [InlineData("2", 7, 2)]
    [InlineData("1d6+1", 7, 5)]
    public void Regain_recovers_all_half_or_the_rolled_amount(string? regain, int max, int expected) =>
        Assert.Equal(expected, ResourceRegain.Amount(regain, max, new FixedDice(4)));

    [Fact]
    public void A_partial_recharge_lowers_the_spent_uses_by_the_regained_amount()
    {
        var character = NewCharacter(Scores(), [new ClassEntry("fighter", null, 3)]);
        var resource = LevelChoiceJson.ParseResource("""{"key":"reserva-ejemplo","name":"Reserva","max":"5*classLevel","recharge":"ShortRest","regain":"1d4+mod:str"}""")!;
        var template = new ResourceTemplate(resource.Key, resource.Name, resource.Calculate(Hero with { OwnerLevel = 3 })!.Total, RechargeKind.ShortRest)
        {
            Regain = resource.RegainAt(Hero with { Modifier = _ => 2 }),
        };
        character.SyncAutoResources([template]);
        var stored = Assert.Single(character.Resources);
        character.SpendResource(stored.Id, 15, Now);

        character.Recharge(RechargeScopes.ShortRest, Now, new FixedDice(3));

        Assert.Equal(("1d4+2", 10), (stored.Regain, stored.Used));
    }

    [Theory]
    [InlineData(5, 19, 1)]
    [InlineData(14, 18, 2)]
    public void Spell_critical_range_and_save_auto_fail_follow_their_tables(int level, int critical, int autoFail)
    {
        var modifiers = LevelChoiceJson.ParseModifiers("""
            [{"kind":"CriticalRange","target":"spell","valueByLevel":{"5":19,"14":18}},
             {"kind":"SpellSaveAutoFail","valueByLevel":{"1":1,"14":2},"valueScale":"classLevel:wizard"}]
            """);
        var character = NewCharacter(Scores(@int: 16), [new ClassEntry("wizard", null, level)]);
        var effects = ChoiceEffects.None with { Modifiers = [.. modifiers.Select(m => FeatureModifier.From("Precisión de ejemplo", m, "wizard"))] };
        var sheet = SheetCalculator.Calculate(new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, effects));

        var wizard = Assert.Single(sheet.Spellcasting);
        Assert.Equal((critical, autoFail, "Precisión de ejemplo"), (wizard.CriticalRange, wizard.SaveAutoFail, wizard.SaveAutoFailSource));
    }
}
