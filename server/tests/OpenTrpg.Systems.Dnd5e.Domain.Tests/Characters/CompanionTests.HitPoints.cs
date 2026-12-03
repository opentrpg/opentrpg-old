using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CompanionTests
{
    [Theory]
    [InlineData("beast", true, null)]
    [InlineData("max(beast, 4*classLevel)", true, 4)]
    [InlineData("max(beast,20*classLevel)", true, 20)]
    [InlineData("max(beast, 0*classLevel)", false, null)]
    [InlineData("max(beast, 21*classLevel)", false, null)]
    [InlineData("4*classLevel", false, null)]
    [InlineData("", false, null)]
    public void Hit_points_texts_are_beast_or_a_maximum_with_the_class_level(string text, bool valid, int? perLevel)
    {
        Assert.Equal(valid, CompanionRule.TryParseHitPoints(text, out var parsed));
        Assert.Equal(perLevel, parsed);
    }

    [Fact]
    public void Hit_points_are_tracked_between_zero_and_the_maximum()
    {
        var companion = CharacterCompanion.Create(Guid.NewGuid(), "lobo-ejemplo", "  Ceniza ", 12, Now);
        Assert.Equal(("Ceniza", 12), (companion.Name, companion.HitPointsCurrent));

        companion.TrackHitPoints(-5, null, 12, Now);
        Assert.Equal(7, companion.HitPointsCurrent);
        companion.TrackHitPoints(-50, null, 12, Now);
        Assert.Equal(0, companion.HitPointsCurrent);
        companion.TrackHitPoints(30, null, 12, Now);
        Assert.Equal(12, companion.HitPointsCurrent);
        companion.TrackHitPoints(null, 4, 12, Now);
        Assert.Equal(4, companion.HitPointsCurrent);

        Assert.Throws<DomainException>(() => companion.TrackHitPoints(null, 13, 12, Now));
        Assert.Throws<DomainException>(() => companion.TrackHitPoints(1, 1, 12, Now));
        Assert.Throws<DomainException>(() => companion.Rename(" ", Now));

        companion.ChangeBeast("pantera-ejemplo", "Sombra", 13, Now);
        Assert.Equal(("pantera-ejemplo", "Sombra", 13), (companion.BeastIndex, companion.Name, companion.HitPointsCurrent));
        Assert.Equal(10, companion.CurrentWithin(10));
    }

    [Fact]
    public void A_hit_point_formula_sums_its_terms_and_the_rule_round_trips_its_extensions()
    {
        Assert.Null(CompanionRule.ParseHitPointsFormula("beast+beast"));
        Assert.Null(CompanionRule.ParseHitPointsFormula("mod:suerte"));
        var terms = CompanionRule.ParseHitPointsFormula("beast + 2*classLevel + mod:int + 1")!;
        var rule = new CompanionRule(30, [], null, false, false)
        {
            CreatureIndexes = ["lobo-ejemplo"],
            MaxCountIsProficiencyBonus = true,
            ChallengeBudgetByLevel = new Dictionary<int, double> { [3] = 0.5, [7] = 1 },
            HitPointsTerms = terms,
            Bonuses = new CompanionBonuses("1", CompanionBonuses.ProficiencyBonus, null, "2"),
            FeaturesByLevel = new Dictionary<int, string> { [3] = "Texto uno.", [7] = "Texto dos." },
        };
        var parsed = CompanionRule.Parse(rule.ToJson())!;
        Assert.Equal((3, 0.5, 1.0, null as double?), (parsed.MaxCountFor(3), parsed.ChallengeBudgetAt(TestVariables.Level(5)), parsed.ChallengeBudgetAt(TestVariables.Level(7))!.Value, new CompanionRule(1, [], null, false, false).ChallengeBudgetAt(TestVariables.Level(5))));
        Assert.Single(parsed.FeaturesAt(5));
        Assert.True(parsed.AllowsCreature("lobo-ejemplo", false, 2, "Huge"));
        Assert.False(parsed.AllowsCreature("otro-ejemplo", true, 0, "Small"));

        var block = CompanionCalculator.Calculate(Wolf, parsed, "ranger", 4, 2, null, new CompanionContext(6, a => a == "int" ? 3 : 0));

        Assert.Equal(23, block.HitPointsMax.Total);
        Assert.Equal([11, 8, 3, 1], block.HitPointsMax.Parts.Select(p => p.Value));
        Assert.Equal(14, block.ArmorClass.Total);
        Assert.Equal(6, block.SavingThrows.Count);
        Assert.Equal(6, block.SavingThrows["dex"].Total);
        Assert.Equal("2d4+4", Assert.Single(block.Attacks, a => a.Name == "Bite").Damage[0].Dice);
    }
}
