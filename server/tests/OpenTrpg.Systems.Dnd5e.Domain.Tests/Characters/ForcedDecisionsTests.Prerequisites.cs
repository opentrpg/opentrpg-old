using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class ForcedDecisionsTests
{
    [Theory]
    [InlineData(1, false, false)]
    [InlineData(1, true, true)]
    [InlineData(2, true, true)]
    public void A_class_with_multiclass_skills_gives_them_from_its_list_or_from_any_skill(int skills, bool fromClassList, bool fromList) =>
        Assert.Equal((skills, fromList), MulticlassRules.SkillsFor(Multiclass(skills, fromClassList)));

    [Fact]
    public void A_class_without_multiclass_skills_gives_none()
    {
        Assert.Null(MulticlassRules.SkillsFor(Multiclass(0, true)));
        Assert.Null(MulticlassRules.SkillsFor(null));
    }

    private static ClassMulticlassing Multiclass(int skills, bool fromClassList) =>
        new(new Dictionary<string, int>(), [], [], [], skills) { SkillsFromAnySkill = !fromClassList };

    [Fact]
    public void A_feat_whose_ability_prerequisite_is_lost_is_invalid()
    {
        var grappler = new OptionDefinition
        {
            Index = "grappler",
            SetId = OptionSets.Feats,
            Name = "Grappler",
            PrerequisitesJson = """{"abilities":{"str":13}}""",
        };
        var character = NewCharacter(Scores(str: 13), [new ClassEntry("fighter", null, 4)]);
        character.RecordChoice(4, "fighter", "asi", new ChoiceSelection { Kind = nameof(LevelChoiceKind.AsiOrFeat), SetId = OptionSets.Feats, Feat = new ChoiceItem("grappler", "Grappler") }, Now);
        OptionDefinition? Find(string index) => index == "grappler" ? grappler : null;

        Assert.Empty(ChoiceValidity.Find(character, Sheet(character), Find));

        character.SetBaseAbilities(Scores(str: 10), Now);
        var invalid = Assert.Single(ChoiceValidity.Find(character, Sheet(character), Find));

        Assert.Equal(("fighter", "asi", OptionSets.Feats, "grappler"), (invalid.ClassIndex, invalid.Key, invalid.SetId, invalid.Item.Index));
        Assert.Contains("Strength 13", invalid.Reason);

        character.RecordChoice(4, "fighter", "asi", new ChoiceSelection { Kind = nameof(LevelChoiceKind.AsiOrFeat), SetId = OptionSets.Feats, Replaced = [invalid.Item] }, Now.AddMinutes(1));
        Assert.Empty(ChoiceValidity.Find(character, Sheet(character), Find));
        Assert.DoesNotContain(character.ActivePicks(), p => p.Item.Index == "grappler");
    }

    [Fact]
    public void An_invocation_needs_its_pact_boon_and_its_level()
    {
        var thirsting = new OptionDefinition
        {
            Index = "thirsting-blade",
            SetId = "eldritch-invocations",
            Name = "Thirsting Blade",
            PrerequisitesJson = """{"minLevel":5,"pactBoon":"pact-of-the-blade"}""",
        };
        var warlock = NewCharacter(Scores(cha: 16), [new ClassEntry("warlock", null, 5)]);
        warlock.RecordChoice(5, "warlock", "eldritch-invocations", new ChoiceSelection { Kind = nameof(LevelChoiceKind.OptionSet), SetId = "eldritch-invocations", Selected = [new ChoiceItem("thirsting-blade", "Thirsting Blade")] }, Now);

        var invalid = Assert.Single(ChoiceValidity.Find(warlock, Sheet(warlock), i => i == thirsting.Index ? thirsting : null));

        Assert.Contains("pact-of-the-blade", invalid.Reason);
        Assert.DoesNotContain("nivel", invalid.Reason);
    }
}
