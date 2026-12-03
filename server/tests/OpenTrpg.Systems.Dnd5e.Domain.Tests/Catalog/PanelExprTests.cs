using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Catalog;

public class PanelExprTests
{
    private static readonly PanelExprContext Context = new(3, 5, 7, a => a switch { "str" => 1, "dex" => 3, "wis" => 2, _ => 0 });

    [Theory]
    [InlineData("8+prof+mod:wis", 13, 13, "13")]
    [InlineData("1d10+classLevel", 6, 15, "1d10+5")]
    [InlineData("2*classLevel+halfClassLevel", 12, 12, "12")]
    [InlineData("halfClassLevelUp+halfClassLevel", 5, 5, "5")]
    [InlineData("mod:max(str,dex)", 3, 3, "3")]
    [InlineData("2d6+1d8+characterLevel", 10, 27, "2d6+1d8+7")]
    public void Expressions_evaluate_to_their_range_and_text(string expr, int min, int max, string text) =>
        Assert.Equal((min, max, text), PanelExpr.Evaluate(expr, Context) is { } value ? (value.Min, value.Max, value.Text) : (0, 0, ""));

    [Theory]
    [InlineData("1d7")]
    [InlineData("mod:luck")]
    [InlineData("mod:max(str)")]
    [InlineData("level")]
    [InlineData("")]
    [InlineData("1000")]
    public void Unsupported_terms_are_rejected(string expr) => Assert.False(PanelExpr.IsValid(expr));

    [Fact]
    public void A_value_by_level_takes_the_highest_entry_not_above_the_level()
    {
        var value = new PanelValue(new Dictionary<int, string> { [1] = "2", [9] = "3", [16] = "4" }, null);

        Assert.Equal(("2", "3", "4"), (value.At(8), value.At(9), value.At(20)));
    }
}
