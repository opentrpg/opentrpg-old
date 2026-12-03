using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CompanionTests
{
    [Fact]
    public void Without_stats_the_creature_keeps_its_own_values()
    {
        var block = Calculate(new CompanionRule());

        Assert.Equal((13, 11), (block.ArmorClass.Total, block.HitPointsMax.Total));
        Assert.Equal((4, 1, 6), (block.SavingThrows["dex"].Total, block.SavingThrows["str"].Total, block.SavingThrows.Count));
        var bite = Assert.Single(block.Attacks, a => a.Name == "Bite");
        Assert.Equal((4, "2d4+2"), (bite.AttackBonus!.Total, bite.Damage[0].Dice));
        Assert.Equal(40, block.Speeds["walk"].Total);
        Assert.Null(block.HitDice);
    }

    [Fact]
    public void Owner_proficiency_goes_to_armor_class_saves_and_damage_and_twice_the_class_level_to_hit_points()
    {
        var rule = WithStats(new CompanionStats
        {
            HitPoints = "self:hp+2*owner:classLevel",
            ArmorClass = "self:ac+owner:prof",
            AttackBonus = "owner:spellAttack",
            DamageBonus = "owner:prof",
            Saves = "owner:prof",
        });

        var block = Calculate(rule);

        Assert.Equal(
            [("base", "Beast AC", 13), ("proficiency", "Character proficiency", 3)],
            block.ArmorClass.Parts.Select(p => (p.Source, p.Label, p.Value)));
        Assert.Equal([11, 10], block.HitPointsMax.Parts.Select(p => p.Value));
        Assert.Equal((7, 4), (block.SavingThrows["dex"].Total, block.SavingThrows["str"].Total));
        var bite = Assert.Single(block.Attacks, a => a.Name == "Bite");
        Assert.Equal(("Character spell attack", 6), (Assert.Single(bite.AttackBonus!.Parts).Label, bite.AttackBonus.Total));
        Assert.Equal(["2d4+5", "1d6+3"], bite.Damage.Select(d => d.Dice));
        Assert.Equal([2, 3], bite.DamageBonus!.Parts.Select(p => p.Value));
    }

    [Fact]
    public void One_chosen_ability_is_shared_by_attack_and_damage()
    {
        var rule = WithStats(new CompanionStats { AttackBonus = "owner:prof+owner:mod:$foco", DamageBonus = "owner:mod:$foco" }, "foco");

        var bite = Assert.Single(Calculate(rule, "wis").Attacks, a => a.Name == "Bite");
        var arcane = Assert.Single(Calculate(rule, "int").Attacks, a => a.Name == "Bite");

        Assert.Equal((5, "Character Wisdom"), (bite.AttackBonus!.Total, bite.AttackBonus.Parts[1].Label));
        Assert.Equal("2d4+4", bite.Damage[0].Dice);
        Assert.Equal((6, "2d4+5"), (arcane.AttackBonus!.Total, arcane.Damage[0].Dice));
    }

    [Fact]
    public void Save_dc_and_speed_replace_the_creature_values()
    {
        var rule = WithStats(new CompanionStats
        {
            SaveDc = "8+owner:prof+owner:mod:wis",
            Speed = new Dictionary<string, string> { ["walk"] = "self:speed:walk+10", ["fly"] = "30" },
        });

        var block = Calculate(rule);

        Assert.Equal(13, Assert.Single(block.Attacks, a => a.Name == "Howl").Save!.Dc);
        Assert.Equal(13, block.SaveDc!.Total);
        Assert.Equal((50, 30), (block.Speeds["walk"].Total, block.Speeds["fly"].Total));
    }

    [Fact]
    public void Ability_bonuses_raise_scores_modifiers_and_saves()
    {
        var block = Calculate(new CompanionRule(), bonuses: new Dictionary<string, int> { ["dex"] = 2, ["str"] = 1 });

        Assert.Equal((17, 13), (block.Abilities["dex"], block.Abilities["str"]));
        Assert.Equal((5, 1), (block.SavingThrows["dex"].Total, block.SavingThrows["str"].Total));
    }

    [Theory]
    [InlineData("2d4+2", "2d4", 2)]
    [InlineData("1d6", "1d6", 0)]
    [InlineData("1d10 - 1", "1d10", -1)]
    [InlineData("special", "special", 0)]
    public void Damage_dice_split_into_dice_and_flat_bonus(string text, string dice, int flat) =>
        Assert.Equal((dice, flat), CompanionCalculator.SplitDice(text));
}
