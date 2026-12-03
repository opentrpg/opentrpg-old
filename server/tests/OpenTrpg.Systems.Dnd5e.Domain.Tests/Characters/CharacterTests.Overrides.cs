using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CharacterTests
{
    [Theory]
    [InlineData("unknown", 1)]
    [InlineData("ability.luck", 10)]
    [InlineData("ability.str", 31)]
    [InlineData("ability.str", 0)]
    [InlineData("save.xyz", 1)]
    [InlineData("skill.Stealth", 1)]
    [InlineData("armorClass", -1)]
    public void Overrides_reject_unknown_fields_and_out_of_range_values(string field, int value)
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.ReplaceOverrides([new OverrideEntry(field, value)], Now));
    }

    [Fact]
    public void Override_fields_admit_the_contract_list()
    {
        Assert.All(OverrideFields.Fixed, f => Assert.True(OverrideFields.IsValid(f)));
        Assert.True(OverrideFields.IsValid("ability.cha"));
        Assert.True(OverrideFields.IsValid("save.wis"));
        Assert.True(OverrideFields.IsValid("skill.animal-handling"));
        Assert.False(OverrideFields.IsValid("skill."));
    }

    [Fact]
    public void Overrides_are_updated_in_place_by_field()
    {
        var character = NewCharacter(overrides: [new OverrideEntry(OverrideFields.Speed, 35), new OverrideEntry(OverrideFields.ArmorClass, 15)]);
        var speed = character.Overrides.Single(o => o.Field == OverrideFields.Speed);

        character.ReplaceOverrides([new OverrideEntry(OverrideFields.Speed, 40, "  Botas  ")], Now);

        Assert.Same(speed, Assert.Single(character.Overrides));
        Assert.Equal((40, "Botas"), (speed.Value, speed.Note));
    }

    [Fact]
    public void Manual_hp_mode_requires_the_hit_points_max_override()
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.SetHpMode(HpMode.Manual, Now));

        character.ApplySheetEdit(new SheetEdit { HpMode = HpMode.Manual, Overrides = [new OverrideEntry(OverrideFields.HitPointsMax, 20)] }, Now);
        Assert.Equal(HpMode.Manual, character.HpMode);
        Assert.Throws<DomainException>(() => character.ReplaceOverrides([], Now));
    }

    [Fact]
    public void Base_abilities_must_be_between_1_and_30()
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.SetBaseAbilities(Scores(str: 0), Now));
        Assert.Throws<DomainException>(() => character.SetBaseAbilities(Scores(cha: 31), Now));
    }
}
