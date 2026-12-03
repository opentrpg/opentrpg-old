using OpenTrpg.Core.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class SrdClassResourcesTests
{
    private static IReadOnlyList<ResourceTemplate> At(string classIndex, int level, int cha = 10, string? subclass = null) =>
        TestClassResources.For(NewCharacter(abilities: Scores(cha: cha), classes: [new ClassEntry(classIndex, subclass, level)]));

    private static (string? Key, int Max, ResourceRecharge Recharge) Shape(ResourceTemplate t) => (t.Key, t.Max, t.Recharge);

    [Fact]
    public void Barbarian_3_has_3_rages_per_long_rest()
    {
        var rage = Assert.Single(At("barbarian", 3));

        Assert.Equal((ClassResourceRules.Rage, 3, ResourceRecharge.LongRest), Shape(rage));
        Assert.Equal((ResourceSourceKinds.Feature, "rage"), (rage.SourceKind, rage.SourceIndex));
    }

    [Theory]
    [InlineData("cleric", 2, ClassResourceRules.ChannelDivinity, "channel-divinity-1-rest")]
    [InlineData("paladin", 3, ClassResourceRules.ChannelDivinity, "channel-divinity")]
    [InlineData("monk", 2, ClassResourceRules.Ki, "ki")]
    [InlineData("sorcerer", 2, ClassResourceRules.SorceryPoints, "font-of-magic")]
    [InlineData("bard", 1, ClassResourceRules.BardicInspiration, "bardic-inspiration-d6")]
    public void Each_class_resource_names_the_srd_feature_that_grants_it(string classIndex, int level, string key, string feature)
    {
        var template = At(classIndex, level).Single(t => t.Key == key);

        Assert.Equal((ResourceSourceKinds.Feature, feature), (template.SourceKind, template.SourceIndex));
    }

    [Theory]
    [InlineData(1, 2)]
    [InlineData(6, 4)]
    [InlineData(12, 5)]
    [InlineData(17, 6)]
    [InlineData(20, ClassResourceRules.Unlimited)]
    public void Rage_count_follows_the_srd_table(int level, int expected) =>
        Assert.Equal(expected, At("barbarian", level).Single().Max);

    [Theory]
    [InlineData(4, 16, 3, ResourceRecharge.LongRest, "d6")]
    [InlineData(5, 16, 3, ResourceRecharge.ShortRest, "d8")]
    [InlineData(5, 8, 1, ResourceRecharge.ShortRest, "d8")]
    [InlineData(15, 10, 1, ResourceRecharge.ShortRest, "d12")]
    public void Bardic_inspiration_uses_charisma_and_recharges_on_short_rest_from_level_5(int level, int cha, int max, ResourceRecharge recharge, string die)
    {
        var inspiration = Assert.Single(At("bard", level, cha));

        Assert.Equal((ClassResourceRules.BardicInspiration, max, recharge, die), (inspiration.Key, inspiration.Max, inspiration.Recharge, inspiration.Dice));
    }

    [Theory]
    [InlineData(1, 0)]
    [InlineData(2, 1)]
    [InlineData(6, 2)]
    [InlineData(18, 3)]
    public void Cleric_channel_divinity_grows_with_level(int level, int expected) =>
        Assert.Equal(expected, At("cleric", level).SingleOrDefault(r => r.Key == ClassResourceRules.ChannelDivinity)?.Max ?? 0);

    [Fact]
    public void Fighter_resources_by_level()
    {
        Assert.Equal([ClassResourceRules.SecondWind], At("fighter", 1).Select(r => r.Key));
        Assert.Equal(new Dictionary<string, int> { ["second-wind"] = 1, ["action-surge"] = 1, ["indomitable"] = 2 }, At("fighter", 13).ToDictionary(r => r.Key!, r => r.Max));
        Assert.Equal(new Dictionary<string, int> { ["second-wind"] = 1, ["action-surge"] = 2, ["indomitable"] = 3 }, At("fighter", 17).ToDictionary(r => r.Key!, r => r.Max));
        Assert.Equal(ResourceRecharge.LongRest, At("fighter", 9).Single(r => r.Key == "indomitable").Recharge);
    }

    [Fact]
    public void Other_classes_follow_the_srd()
    {
        Assert.Empty(At("monk", 1));
        Assert.Equal(("ki", 5, ResourceRecharge.ShortRest), Shape(At("monk", 5).Single()));
        Assert.Equal(("wild-shape", 2, ResourceRecharge.ShortRest), Shape(At("druid", 2).Single()));
        Assert.Equal(ClassResourceRules.Unlimited, At("druid", 20).Single().Max);
        Assert.Equal(("natural-recovery", 1, ResourceRecharge.LongRest), Shape(At("druid", 2, subclass: "land").Single(r => r.Key == "natural-recovery")));
        Assert.Equal(("sorcery-points", 4, ResourceRecharge.LongRest), Shape(At("sorcerer", 4).Single()));
        Assert.Equal(("arcane-recovery", 1, ResourceRecharge.LongRest), Shape(At("wizard", 1).Single()));
        Assert.Equal([("channel-divinity", 1, ResourceRecharge.ShortRest), ("lay-on-hands", 15, ResourceRecharge.LongRest)], At("paladin", 3).Select(Shape).OrderBy(r => r.Key));
        Assert.Single(At("paladin", 2));
        Assert.Empty(At("warlock", 10));
        Assert.Empty(At("rogue", 10));
        Assert.Empty(At("ranger", 10));
    }

    [Fact]
    public void Channel_divinity_from_two_classes_does_not_stack()
    {
        var character = NewCharacter(classes: [new ClassEntry("cleric", null, 6), new ClassEntry("paladin", null, 3)]);

        var templates = TestClassResources.For(character);

        Assert.Equal(2, templates.Single(t => t.Key == ClassResourceRules.ChannelDivinity).Max);
        Assert.Equal(2, templates.Count);
    }

    [Fact]
    public void Barbarian_3_character_gets_rage_3_after_sync()
    {
        var character = NewCharacter(classes: [new ClassEntry("barbarian", null, 3)]);

        character.SyncAutoResources(TestClassResources.For(character));

        var rage = Assert.Single(character.Resources);
        Assert.Equal(("rage", 3, 0, true), (rage.Key, rage.Max, rage.Used, rage.IsAuto));
    }

    [Fact]
    public void SyncAutoResources_keeps_used_by_key_caps_it_and_removes_what_no_longer_applies()
    {
        var character = NewCharacter(classes: [new ClassEntry("fighter", null, 2)]);
        character.SyncAutoResources(TestClassResources.For(character));
        var manual = character.AddManualResource("Varita", 7, ResourceRecharge.Dawn, Now);
        var secondWind = character.Resources.Single(r => r.Key == "second-wind");
        var actionSurge = character.Resources.Single(r => r.Key == "action-surge");
        character.SpendResource(secondWind.Id, 1, Now);
        character.SpendResource(actionSurge.Id, 1, Now);
        character.SpendResource(manual.Id, 3, Now);

        character.ReplaceClasses([new ClassEntry("fighter", null, 17)], Now);
        character.SyncAutoResources(TestClassResources.For(character));

        Assert.Same(secondWind, character.Resources.Single(r => r.Key == "second-wind"));
        Assert.Equal(1, secondWind.Used);
        Assert.Equal((2, 1), (actionSurge.Max, actionSurge.Used));
        Assert.Equal(0, character.Resources.Single(r => r.Key == "indomitable").Used);

        character.ReplaceClasses([new ClassEntry("wizard", null, 1)], Now);
        character.SyncAutoResources(TestClassResources.For(character));

        Assert.Equal([null, "arcane-recovery"], character.Resources.Select(r => r.Key).Order());
        Assert.Equal(3, manual.Used);
    }

    [Fact]
    public void SyncAutoResources_caps_used_when_the_maximum_drops()
    {
        var character = NewCharacter(classes: [new ClassEntry("barbarian", null, 6)]);
        character.SyncAutoResources(TestClassResources.For(character));
        var rage = character.Resources.Single();
        character.SpendResource(rage.Id, 4, Now);

        character.ReplaceClasses([new ClassEntry("barbarian", null, 1)], Now);
        character.SyncAutoResources(TestClassResources.For(character));

        Assert.Equal((2, 2), (rage.Max, rage.Used));
    }
}
