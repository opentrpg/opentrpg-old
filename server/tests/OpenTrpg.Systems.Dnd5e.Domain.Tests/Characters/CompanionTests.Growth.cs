using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CompanionTests
{
    private static readonly CompanionRule Cohort = WithStats(new CompanionStats
    {
        HitPoints = "self:hp+(owner:classLevel-1)d(self:hitDie)+(owner:classLevel-1)*self:mod:con",
    });

    [Fact]
    public void Fixed_hit_points_count_each_die_like_fixed_level_up_hit_points()
    {
        var block = Calculate(Cohort);

        Assert.Equal(11 + 20 + 4, block.HitPointsMax.Total);
        Assert.Equal("Hit dice 4d8 (average)", block.HitPointsMax.Parts[1].Label);
        Assert.Equal(("4d8", 4, 32, false), (block.HitDice!.Text, block.HitDice.Count, block.HitDice.Max, block.HitDice.Pending));
    }

    [Fact]
    public void Rolled_hit_points_use_the_entered_total_and_ask_again_when_the_dice_grow()
    {
        var rolled = Calculate(Cohort, roll: new CompanionHitDiceRoll(true, 22, 4));
        var grown = Calculate(Cohort, roll: new CompanionHitDiceRoll(true, 15, 3));
        var missing = Calculate(Cohort, roll: new CompanionHitDiceRoll(true, null, null));

        Assert.Equal((37, false, "Hit dice 4d8 (rolled)"), (rolled.HitPointsMax.Total, rolled.HitDice!.Pending, rolled.HitPointsMax.Parts[1].Label));
        Assert.Equal((11 + 15 + 5 + 4, true), (grown.HitPointsMax.Total, grown.HitDice!.Pending));
        Assert.Equal((35, true), (missing.HitPointsMax.Total, missing.HitDice!.Pending));
        Assert.Equal(20, Calculate(Cohort, roll: new CompanionHitDiceRoll(true, 22, 4), maxOverride: 20).HitPointsMax.Total);
    }

    [Fact]
    public void Archetype_features_join_the_common_ones_at_the_owner_class_level()
    {
        var rule = new CompanionRule
        {
            Growth = new CompanionGrowth
            {
                AbilityImprovements = CompanionRule.WithOwner,
                FeaturesByLevel = new Dictionary<int, string> { [3] = "Común." },
                Archetypes = [new CompanionArchetype("escudero", "Escudero", new Dictionary<int, string> { [2] = "Dos.", [6] = "Seis.", [10] = "Diez." })],
            },
        };
        var parsed = CompanionRule.Parse(rule.ToJson())!;

        Assert.True(parsed.ImprovesWithOwner);
        Assert.Equal([2, 3, 6], parsed.FeaturesAt(6, "escudero").Select(f => f.Level));
        Assert.Equal([3], parsed.FeaturesAt(6).Select(f => f.Level));
    }

    [Fact]
    public void The_group_limit_is_a_formula_and_the_budget_a_scaled_table()
    {
        var rule = CompanionRule.Parse(new CompanionRule
        {
            Creatures = new CompanionCreatures { Indexes = ["lobo-ejemplo"] },
            Group = new CompanionGroup
            {
                MaxCount = "owner:prof",
                ChallengeBudget = new CompanionChallengeBudget(new Dictionary<int, double> { [2] = 0.5, [6] = 1 }),
            },
        }.ToJson())!;
        var byProficiency = rule with { Group = rule.Group with { ChallengeBudget = new CompanionChallengeBudget(new Dictionary<int, double> { [3] = 2 }, "prof") } };

        Assert.Equal((3, 0.5), (rule.MaxCountAt(Variables()), rule.ChallengeBudgetAt(Variables())));
        Assert.Equal(2, byProficiency.ChallengeBudgetAt(Variables()));
        Assert.Equal((1, null as double?), (new CompanionRule().MaxCountAt(Variables()), new CompanionRule().ChallengeBudgetAt(Variables())));
        Assert.True(rule.AllowsCreature("lobo-ejemplo", "construct", 5, "Huge"));
        Assert.False(rule.AllowsCreature("otro-ejemplo", "beast", 0, "Small"));
        Assert.True(Cohort.AllowsCreature("otro-ejemplo", "beast", 1, "Small"));
        Assert.False(Cohort.AllowsCreature("otro-ejemplo", "undead", 1, "Small"));
    }

    [Fact]
    public void Hit_points_are_tracked_between_zero_and_the_maximum_and_choices_are_kept()
    {
        var companion = CharacterCompanion.Create(Guid.NewGuid(), "lobo-ejemplo", "  Ceniza ", Now);
        companion.RestoreHitPoints(12, Now);
        companion.Choose("wis", "escudero", Now);
        companion.RecordHitDice(9, 2, Now);
        companion.SetAbilityBonuses(new Dictionary<string, int> { ["str"] = 2, ["dex"] = 0 }, Now);

        companion.TrackHitPoints(-5, null, 12, Now);
        Assert.Equal(("Ceniza", 7), (companion.Name, companion.HitPointsCurrent));
        Assert.Throws<DomainException>(() => companion.TrackHitPoints(null, 13, 12, Now));
        Assert.Equal(("wis", "escudero", 9, 2), (companion.Ability, companion.Archetype, companion.HitDiceRolled, companion.HitDiceCount));
        Assert.Equal(new Dictionary<string, int> { ["str"] = 2 }, companion.AbilityBonuses);

        companion.ChangeBeast("pantera-ejemplo", "Sombra", Now);
        Assert.Equal(("pantera-ejemplo", null as int?), (companion.BeastIndex, companion.HitDiceRolled));
    }
}
