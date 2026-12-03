using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CombatCalculatorTests
{
    private static readonly ItemTemplate Rapier = Weapon("rapier", "Rapier", "Martial Melee", "1d8", "Piercing", properties: ["finesse"]);

    private static readonly ItemTemplate Shortbow = Weapon(
        "shortbow", "Shortbow", "Simple Ranged", "1d6", "Piercing", properties: ["ammunition", "range", "two-handed"], range: (80, 320));

    private static readonly ItemTemplate Handaxe = Weapon(
        "handaxe", "Handaxe", "Simple Melee", "1d6", "Slashing", properties: ["light", "thrown"], range: (20, 60));

    private static readonly ItemTemplate Quarterstaff = Weapon(
        "quarterstaff", "Quarterstaff", "Simple Melee", "1d6", "Bludgeoning", versatile: "1d8", properties: ["versatile"]);

    [Fact]
    public void Fighter_1_with_Str_16_and_a_longsword_hits_at_plus_5_for_1d8_plus_3()
    {
        var character = NewCharacter(Scores(str: 16), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("martial-weapons")]);

        var attacks = Attacks(character, TestItems.Longsword);

        var sword = attacks[0];
        Assert.Equal(("Longsword", 5, "1d8+3", "1d10+3", "Slashing"), (sword.Name, sword.AttackBonus, sword.Damage, sword.VersatileDamage, sword.DamageType));
        Assert.Equal(["versatile"], sword.Properties);
        Assert.Null(sword.Range);
        Assert.Null(sword.Notes);
        var unarmed = attacks[1];
        Assert.Equal((CombatCalculator.UnarmedStrikeName, 5, "1+3", "Bludgeoning"), (unarmed.Name, unarmed.AttackBonus, unarmed.Damage, unarmed.DamageType));
        Assert.Null(unarmed.ItemId);
    }

    [Fact]
    public void Rogue_with_a_rapier_uses_Dex_through_finesse()
    {
        var character = NewCharacter(Scores(str: 10, dex: 16), [new ClassEntry("rogue", null, 1)], [WeaponProficiency("rapiers")]);

        var rapier = Attacks(character, Rapier)[0];

        Assert.Equal((5, "1d8+3"), (rapier.AttackBonus, rapier.Damage));
    }

    [Fact]
    public void Finesse_keeps_Str_when_it_is_higher()
    {
        var character = NewCharacter(Scores(str: 16, dex: 12), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("martial-weapons")]);

        var rapier = Attacks(character, Rapier)[0];

        Assert.Equal((5, "1d8+3"), (rapier.AttackBonus, rapier.Damage));
    }

    [Fact]
    public void Ranged_weapon_uses_Dex_even_when_Str_is_higher()
    {
        var character = NewCharacter(Scores(str: 16, dex: 12), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("simple-weapons")]);

        var bow = Attacks(character, Shortbow)[0];

        Assert.Equal((3, "1d6+1", "80/320"), (bow.AttackBonus, bow.Damage, bow.Range));
    }

    [Fact]
    public void Thrown_melee_weapon_uses_Str()
    {
        var character = NewCharacter(Scores(str: 14, dex: 18), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("simple-weapons")]);

        var axe = Attacks(character, Handaxe)[0];

        Assert.Equal((4, "1d6+2", "20/60"), (axe.AttackBonus, axe.Damage, axe.Range));
    }

    [Fact]
    public void Weapon_without_proficiency_does_not_add_the_proficiency_bonus()
    {
        var character = NewCharacter(Scores(str: 14), [new ClassEntry("wizard", null, 1)], [WeaponProficiency("daggers")]);

        var sword = Attacks(character, TestItems.Longsword)[0];

        Assert.Equal((2, "1d8+2"), (sword.AttackBonus, sword.Damage));
    }

    [Theory]
    [InlineData("longswords")]
    [InlineData("longsword")]
    [InlineData("Martial Weapons")]
    [InlineData("martial-weapons")]
    public void Proficiency_matches_the_weapon_or_its_category_in_any_accepted_form(string key)
    {
        var character = NewCharacter(Scores(str: 10), [new ClassEntry("rogue", null, 1)], [WeaponProficiency(key)]);

        Assert.Equal(2, Attacks(character, TestItems.Longsword)[0].AttackBonus);
    }

    [Fact]
    public void Plural_dataset_proficiency_of_a_two_word_weapon_matches()
    {
        var crossbow = Weapon("crossbow-light", "Crossbow, light", "Simple Ranged", "1d8", "Piercing", properties: ["ammunition", "loading"]);
        var character = NewCharacter(Scores(dex: 14), [new ClassEntry("wizard", null, 1)], [WeaponProficiency("crossbows-light")]);

        Assert.Equal(4, Attacks(character, crossbow)[0].AttackBonus);
    }

    [Fact]
    public void Item_overrides_add_attack_and_damage_bonuses_and_effects_become_notes()
    {
        var character = NewCharacter(Scores(str: 8), [new ClassEntry("fighter", null, 1)], [WeaponProficiency("martial-weapons")]);
        var magic = TestItems.Overrides(new Dnd5eItemOverrides { AttackBonus = 1, DamageBonus = 0, Effects = ["Brilla", "+1 a ataque"] });

        var sword = CombatCalculator.Attacks(character, Sheet(character), [new EquippedWeapon(Guid.NewGuid(), "longsword", TestItems.Effective(TestItems.Longsword, magic))])[0];

        Assert.Equal((-1 + 2 + 1, "1d8-1", "1d10-1", "Brilla; +1 a ataque"), (sword.AttackBonus, sword.Damage, sword.VersatileDamage, sword.Notes));
    }

    [Fact]
    public void Non_weapons_are_ignored_and_the_unarmed_strike_is_always_last()
    {
        var character = NewCharacter(Scores(str: 10), [new ClassEntry("fighter", null, 1)]);

        var attacks = Attacks(character, TestItems.Shield, TestItems.ChainMail);

        var unarmed = Assert.Single(attacks);
        Assert.Equal((2, "1"), (unarmed.AttackBonus, unarmed.Damage));
    }

    private static IReadOnlyList<AttackValue> Attacks(Dnd5eCharacter character, params ItemTemplate[] equipped) =>
        CombatCalculator.Attacks(character, Sheet(character), equipped.Select(t => new EquippedWeapon(Guid.NewGuid(), t.Index, TestItems.Effective(t))));

    private static ProficiencyEntry WeaponProficiency(string key) => new(ProficiencyType.Weapon, key, false, ProficiencySource.Class);

    private static Dnd5eCharacter WithResources(Dnd5eCharacter character)
    {
        character.SyncAutoResources(SrdFeatures.Resources(character));
        return character;
    }

    private static ItemTemplate Weapon(
        string index,
        string name,
        string subcategory,
        string dice,
        string damageType,
        string? versatile = null,
        IReadOnlyList<string>? properties = null,
        (int Normal, int Long)? range = null) =>
        ItemTemplate.CreateCatalog(Dnd5eCatalogSources.Srd, index, new Dnd5eItemData
        {
            Name = name,
            Category = ItemCategory.Weapon,
            Subcategory = subcategory,
            DamageDice = dice,
            DamageType = damageType,
            VersatileDice = versatile,
            Properties = properties ?? [],
            RangeNormal = range?.Normal,
            RangeLong = range?.Long,
        }.ToTemplateData(), Now);
}
