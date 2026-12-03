using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CombatCalculatorTests
{
    private static readonly ItemTemplate DoubleHammer = ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, "martillo-doble", new Dnd5eItemData
    {
        Name = "Martillo doble",
        Category = ItemCategory.Weapon,
        Subcategory = "Exotic Melee",
        DamageDice = "1d8",
        DamageType = "slashing",
        SystemDataJson = """
            {"modes":[{"key":"filo","name":"Filo","weapon":{"subcategory":"Exotic Melee","damage":{"dice":"1d8","type":"slashing"},"properties":[]}},
              {"key":"maza","name":"Maza","proficiencyAs":"warhammer","modifiers":[{"kind":"AttackBonus","value":1}],
               "weapon":{"subcategory":"Exotic Melee","damage":{"dice":"1d12","type":"bludgeoning"},"properties":["heavy","reach","two-handed"],"requires":{"str":16}}}],
             "defaultMode":"filo","switchCost":"BonusAction"}
            """,
    }.ToTemplateData(), Now);

    [Fact]
    public void Only_the_active_mode_gives_an_attack_line_and_the_default_mode_applies_without_a_choice()
    {
        var character = NewCharacter(Scores(str: 14), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("warhammer")]);

        var line = Assert.Single(ModeAttacks(character, null), a => a.ItemId is not null);

        Assert.Equal(("1d8+2", "slashing", 2), (line.Damage, line.DamageType, line.AttackBonus));
        Assert.Equal(new ItemModeRef("filo", "Filo"), line.Modes!.Active);
        Assert.Equal(["filo", "maza"], line.Modes.Modes.Select(m => m.Key));
        Assert.Equal(SwitchCost.BonusAction, line.Modes.SwitchCost);
        Assert.Empty(line.Warnings);
    }

    [Fact]
    public void The_active_mode_brings_its_damage_requirements_proficiency_and_modifiers()
    {
        var character = NewCharacter(Scores(str: 14), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("warhammer")]);

        var line = Assert.Single(ModeAttacks(character, "maza"), a => a.ItemId is not null);

        Assert.Equal(("1d12+2", "bludgeoning", 2 + 2 + 1), (line.Damage, line.DamageType, line.AttackBonus));
        Assert.Equal(["heavy", "reach", "two-handed"], line.Properties);
        Assert.Contains(line.AttackBreakdown.Parts, p => p.Source == BreakdownSources.Proficiency);
        Assert.Contains("16", Assert.Single(line.Warnings), StringComparison.Ordinal);
        Assert.Equal("maza", line.Modes!.Active.Key);
    }

    [Fact]
    public void An_unknown_stored_mode_falls_back_to_the_default_mode()
    {
        var character = NewCharacter(Scores(str: 14), [new ClassEntry("fighter", null, 1)]);

        Assert.Equal("filo", Assert.Single(ModeAttacks(character, "garra"), a => a.ItemId is not null).Modes!.Active.Key);
    }

    [Fact]
    public void An_item_mode_condition_holds_only_while_that_mode_is_active()
    {
        var character = NewCharacter(Scores(str: 14), [new ClassEntry("fighter", null, 1)]);
        var sheet = WithModifiers(character, ("""{"itemMode":"maza"}""", 2));
        AttackValue Line(string mode) => CombatCalculator.Attacks(character, sheet, [Equipped(mode)]).Single(a => a.ItemId is not null);

        Assert.Equal(("1d8+2", "1d12+4"), (Line("filo").Damage, Line("maza").Damage));
        Assert.Equal("with the weapon in its maza mode", Assert.Single(Line("maza").DamageBreakdown.Parts, p => p.Value == 2 && p.Condition is not null).Condition);
    }

    [Fact]
    public void Applying_a_mode_twice_keeps_one_copy_of_its_modifiers()
    {
        var once = ItemModes.Apply(TestItems.Effective(DoubleHammer), "maza");

        var twice = ItemModes.Apply(once, "filo");

        Assert.Same(once, twice);
        Assert.Equal(1, twice.Dnd5e.AttackBonus);
        Assert.Equal("Exotic Melee", twice.Subcategory);
    }

    private static IReadOnlyList<AttackValue> ModeAttacks(Dnd5eCharacter character, string? mode) =>
        CombatCalculator.Attacks(character, Sheet(character), [Equipped(mode)]);

    private static EquippedWeapon Equipped(string? mode) =>
        ItemModes.Apply(new EquippedWeapon(Guid.NewGuid(), "martillo-doble", TestItems.Effective(DoubleHammer)), mode);
}
