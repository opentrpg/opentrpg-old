using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog.Formulas;

public class FormulaParseTests
{
    private static readonly FormulaVocabulary Character = FormulaVocabulary.Character.WithChoiceKeys(["lanza-bruma"]);

    [Theory]
    [InlineData("", FormulaErrorKind.Empty)]
    [InlineData("1d7", FormulaErrorKind.DiceSides)]
    [InlineData("1dlevel", FormulaErrorKind.DiceSides)]
    [InlineData("mod:luck", FormulaErrorKind.UnknownAbility)]
    [InlineData("mod:max(str)", FormulaErrorKind.MinMaxArguments)]
    [InlineData("min(level)", FormulaErrorKind.MinMaxArguments)]
    [InlineData("ceil(level)", FormulaErrorKind.CeilArgument)]
    [InlineData("proficiencyBonus", FormulaErrorKind.UnknownName)]
    [InlineData("characterLevel", FormulaErrorKind.UnknownName)]
    [InlineData("speed:fly", FormulaErrorKind.UnknownName)]
    [InlineData("1000", FormulaErrorKind.NumberRange)]
    [InlineData("21d6", FormulaErrorKind.DiceCount)]
    [InlineData("2*1d6", FormulaErrorKind.DicePlacement)]
    [InlineData("1d6*2", FormulaErrorKind.DicePlacement)]
    [InlineData("min(1d6,2)", FormulaErrorKind.DicePlacement)]
    [InlineData("(1d6+1)", FormulaErrorKind.DicePlacement)]
    [InlineData("3-1d6", FormulaErrorKind.DicePlacement)]
    [InlineData("self:hp", FormulaErrorKind.ScopeNotAllowed)]
    [InlineData("mod:$otra-eleccion", FormulaErrorKind.UnknownChoice)]
    [InlineData("1+", FormulaErrorKind.UnexpectedEnd)]
    [InlineData("1+#", FormulaErrorKind.Unexpected)]
    [InlineData("(((((1)))))", FormulaErrorKind.TooDeep)]
    public void Invalid_character_formulas_report_their_error(string text, FormulaErrorKind kind) =>
        Assert.Equal(kind, Assert.Single(Formula.Parse(text, Character).Errors).Kind);

    [Theory]
    [InlineData("self:level", FormulaErrorKind.NameNotInScope)]
    [InlineData("owner:hp", FormulaErrorKind.NameNotInScope)]
    [InlineData("prof", FormulaErrorKind.ScopeNotAllowed)]
    [InlineData("pilot:prof", FormulaErrorKind.ScopeNotAllowed)]
    [InlineData("self:speed:sail", FormulaErrorKind.UnknownName)]
    public void Companion_formulas_need_a_valid_scope_for_each_name(string text, FormulaErrorKind kind) =>
        Assert.Equal(kind, Assert.Single(Formula.Parse(text, FormulaVocabulary.Companion).Errors).Kind);

    [Theory]
    [InlineData("pilot:level", FormulaErrorKind.UnknownName)]
    [InlineData("owner:prof", FormulaErrorKind.ScopeNotAllowed)]
    [InlineData("self:attacksPerAction", FormulaErrorKind.NameNotInScope)]
    public void Pilot_formulas_only_know_the_pilot_names(string text, FormulaErrorKind kind) =>
        Assert.Equal(kind, Assert.Single(Formula.Parse(text, FormulaVocabulary.Pilot).Errors).Kind);

    [Fact]
    public void Limits_on_length_terms_and_depth_are_enforced()
    {
        var twentyOne = string.Join("+", Enumerable.Repeat("1", 21));
        var twenty = string.Join("+", Enumerable.Repeat("1", 20));
        var tooLong = string.Join("+", Enumerable.Repeat("1", 101));

        Assert.Equal(FormulaErrorKind.TooManyTerms, Assert.Single(Formula.Parse(twentyOne, Character).Errors).Kind);
        Assert.Empty(Formula.Parse(twenty, Character).Errors);
        Assert.Equal(FormulaErrorKind.TooLong, Assert.Single(Formula.Parse(tooLong, Character).Errors).Kind);
        Assert.Empty(Formula.Parse("((((1))))", Character).Errors);
    }

    [Fact]
    public void An_error_names_its_subject_and_position() =>
        Assert.Equal(new FormulaError(FormulaErrorKind.Unexpected, "#", 3), Assert.Single(Formula.Parse("1+#", Character).Errors));

    [Fact]
    public void Caller_added_names_need_their_key_pattern()
    {
        var vocabulary = Character.WithKeyed(FormulaScope.Unscoped, "resource");

        Assert.Empty(Formula.Parse("resource:chispas-ejemplo+1", vocabulary).Errors);
        Assert.Equal(FormulaErrorKind.UnknownName, Assert.Single(Formula.Parse("resource:Chispas", vocabulary).Errors).Kind);
        Assert.Equal(FormulaErrorKind.UnknownName, Assert.Single(Formula.Parse("resource:chispas", Character).Errors).Kind);
    }

    [Fact]
    public void A_valid_formula_keeps_its_trimmed_text_and_top_level_terms()
    {
        var formula = Formula.Require("  8 + prof + mod:$lanza-bruma ", Character);

        Assert.Equal("8 + prof + mod:$lanza-bruma", formula.Text);
        Assert.Equal(["8", "prof", "mod:$lanza-bruma"], formula.Terms.Select(t => t.Source));
    }
}
