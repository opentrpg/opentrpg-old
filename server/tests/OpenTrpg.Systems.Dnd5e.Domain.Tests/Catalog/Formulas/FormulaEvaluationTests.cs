using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog.Formulas;

public class FormulaEvaluationTests
{
    private static readonly FormulaVocabulary Character = FormulaVocabulary.Character
        .WithChoiceKeys(["lanza-bruma"])
        .WithKeyed(FormulaScope.Unscoped, "resource");

    [Theory]
    [InlineData("8+prof+mod:wis", 13, 13, "13")]
    [InlineData("1d10+classLevel", 6, 15, "1d10+5")]
    [InlineData("2*classLevel+halfClassLevel", 12, 12, "12")]
    [InlineData("halfClassLevelUp+halfClassLevel", 5, 5, "5")]
    [InlineData("mod:max(str,dex)", 3, 3, "3")]
    [InlineData("2d6+1d8+level", 10, 27, "2d6+1d8+7")]
    [InlineData("1d6 - 1", 0, 5, "1d6-1")]
    [InlineData("level/2", 3, 3, "3")]
    [InlineData("(0-level)/2", -4, -4, "-4")]
    [InlineData("ceil(level/2)", 4, 4, "4")]
    [InlineData("ceil((0-level)/2)", -3, -3, "-3")]
    [InlineData("min(prof, 2) + max(1, mod:dex)", 5, 5, "5")]
    [InlineData("spellAttack+spellDc+ac+hpMax+score:wis", 102, 102, "102")]
    [InlineData("mod:$lanza-bruma+prof", 7, 7, "7")]
    [InlineData("(halfClassLevel)d6+1d4", 3, 16, "2d6+1d4")]
    [InlineData("(level-7)d6+2", 2, 2, "2")]
    [InlineData("resource:chispas-ejemplo+1", 6, 6, "6")]
    public void Character_formulas_evaluate_to_their_range_and_text(string text, int min, int max, string result)
    {
        var value = FakeFormulaVariables.Evaluate(text, Character);

        Assert.Equal((min, max, result), (value.Min, value.Max, value.Text));
    }

    [Fact]
    public void Each_top_level_term_gives_a_breakdown_line()
    {
        var value = FakeFormulaVariables.Evaluate("2d6 + mod:dex - 1", Character);

        Assert.Equal(
            [new FormulaTermValue("2d6", "2d6"), new FormulaTermValue("mod:dex", "3"), new FormulaTermValue("-1", "-1")],
            value.Terms);
        Assert.False(value.IsFixed);
        Assert.True(FakeFormulaVariables.Evaluate("prof+1", Character).IsFixed);
    }

    [Theory]
    [InlineData("owner:prof+self:hp", 13, 13, "13")]
    [InlineData("(self:hitDice)dself:hitDie+owner:mod:wis", 5, 19, "2d8+3")]
    [InlineData("(owner:level*20)d6", 40, 240, "40d6")]
    [InlineData("self:speed:fly/2+self:ac+self:mod:con", 44, 44, "44")]
    [InlineData("owner:halfClassLevel+self:hitDie", 10, 10, "10")]
    public void Companion_formulas_read_the_owner_and_the_creature(string text, int min, int max, string result)
    {
        var value = FakeFormulaVariables.Evaluate(text, FormulaVocabulary.Companion);

        Assert.Equal((min, max, result), (value.Min, value.Max, value.Text));
    }

    [Fact]
    public void A_choice_is_shared_by_every_formula_that_names_it_in_its_scope()
    {
        var vocabulary = FormulaVocabulary.Companion.WithChoiceKeys(["lanza-bruma"]);

        Assert.Equal("1d8+1", FakeFormulaVariables.Evaluate("1d8+owner:mod:$lanza-bruma", vocabulary).Text);
    }

    [Theory]
    [InlineData("pilot:prof+pilot:mod:str*pilot:attacksPerAction", "10")]
    [InlineData("self:hp+pilot:prof", "15")]
    public void Pilot_formulas_read_the_pilot_and_the_entity(string text, string result) =>
        Assert.Equal(result, FakeFormulaVariables.Evaluate(text, FormulaVocabulary.Pilot).Text);

    [Fact]
    public void A_name_the_caller_does_not_provide_throws() =>
        Assert.Throws<KeyNotFoundException>(() => FakeFormulaVariables.Evaluate("mod:cha", Character));
}
