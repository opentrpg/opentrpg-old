using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;

public partial class ItemModifierTests
{
    [Fact]
    public void Normalize_trims_and_lowercases_the_target()
    {
        Assert.Equal(new ItemModifier(ItemModifierKind.AbilityBonus, "dex", 3), new ItemModifier(ItemModifierKind.AbilityBonus, " DEX ", 3).Normalize());
        Assert.Equal(new ItemModifier(ItemModifierKind.SaveBonus, null, 1), new ItemModifier(ItemModifierKind.SaveBonus, "  ", 1).Normalize());
        Assert.Equal("sleight-of-hand", new ItemModifier(ItemModifierKind.SkillBonus, "Sleight-Of-Hand", 2).Normalize().Target);
    }

    [Theory]
    [InlineData(ItemModifierKind.AbilityBonus, null, 1)]
    [InlineData(ItemModifierKind.AbilityBonus, "luck", 1)]
    [InlineData(ItemModifierKind.AbilitySet, null, 19)]
    [InlineData(ItemModifierKind.AbilitySet, "str", 0)]
    [InlineData(ItemModifierKind.AbilitySet, "str", 31)]
    [InlineData(ItemModifierKind.SaveBonus, "stealth", 1)]
    [InlineData(ItemModifierKind.ArmorClassBonus, "dex", 1)]
    [InlineData(ItemModifierKind.ArmorClassBonus, null, -11)]
    [InlineData(ItemModifierKind.SpeedBonus, null, 31)]
    [InlineData((ItemModifierKind)99, null, 1)]
    public void Invalid_modifiers_are_rejected(ItemModifierKind kind, string? target, int value)
    {
        var modifier = new ItemModifier(kind, target, value);

        Assert.NotNull(modifier.Validate());
        Assert.Throws<DomainException>(() => modifier.Normalize());
    }

    [Theory]
    [InlineData(ItemModifierKind.AbilitySet, "str", 1)]
    [InlineData(ItemModifierKind.AbilitySet, "str", 30)]
    [InlineData(ItemModifierKind.SaveBonus, null, 1)]
    [InlineData(ItemModifierKind.SaveBonus, "wis", -10)]
    [InlineData(ItemModifierKind.SkillBonus, null, 2)]
    [InlineData(ItemModifierKind.SkillBonus, "stealth", 2)]
    [InlineData(ItemModifierKind.HitPointsMaxBonus, null, 30)]
    public void Valid_modifiers_pass(ItemModifierKind kind, string? target, int value) =>
        Assert.Null(new ItemModifier(kind, target, value).Validate());

    [Fact]
    public void An_item_has_at_most_ten_modifiers()
    {
        var eleven = Enumerable.Repeat(new ItemModifier(ItemModifierKind.SpeedBonus, null, 5), Dnd5eItemLimits.MaxModifiers + 1).ToList();

        Assert.Throws<DomainException>(() => ItemModifier.NormalizeAll(eleven));
        Assert.Throws<DomainException>(() => new Dnd5eItemOverrides { Modifiers = eleven }.Normalize());
        Assert.Throws<DomainException>(() => Template("Demasiado", ItemCategory.MagicItem, eleven));
    }

    [Fact]
    public void Overrides_keep_replace_or_remove_the_template_modifiers()
    {
        var template = Template("Guantes", ItemCategory.MagicItem, [new ItemModifier(ItemModifierKind.AbilityBonus, "dex", 3)]);

        Assert.Equal(template.Dnd5e.Modifiers, EffectiveItem.Resolve(template, ItemOverrides.None()).Dnd5e.Modifiers);
        Assert.Empty(EffectiveItem.Resolve(template, TestItems.Overrides(new Dnd5eItemOverrides { Modifiers = [] })).Dnd5e.Modifiers);
        var replaced = new Dnd5eItemOverrides { Modifiers = [new ItemModifier(ItemModifierKind.AbilityBonus, "str", 1)] };
        Assert.Equal(replaced.Modifiers, EffectiveItem.Resolve(template, TestItems.Overrides(replaced)).Dnd5e.Modifiers);
        Assert.True(EffectiveItem.Resolve(template, TestItems.Overrides(new Dnd5eItemOverrides { Modifiers = [] })).IsCustom);
    }

    [Fact]
    public void An_empty_modifier_list_survives_normalization_and_copy()
    {
        var overrides = TestItems.Overrides(new Dnd5eItemOverrides { Modifiers = [] });

        Assert.False(overrides.IsEmpty);
        Assert.NotNull(Dnd5eItemOverrides.Parse(overrides.Normalize().SystemJson).Normalize().Modifiers);
        Assert.Empty(Dnd5eItemOverrides.Parse(overrides.Copy().SystemJson).Modifiers!);
        Assert.Null(Dnd5eItemOverrides.Parse(ItemOverrides.None().Normalize().SystemJson).Normalize().Modifiers);
    }

    [Fact]
    public void Legacy_attack_and_damage_bonuses_become_modifiers()
    {
        var item = EffectiveItem.Resolve(TestItems.Longsword, TestItems.Overrides(new Dnd5eItemOverrides { AttackBonus = 1, DamageBonus = 2 }));

        Assert.Equal(
            [new ItemModifier(ItemModifierKind.AttackBonus, null, 1), new ItemModifier(ItemModifierKind.DamageBonus, null, 2)],
            item.Dnd5e.Modifiers);
        Assert.Equal((1, 2), (item.Dnd5e.AttackBonus, item.Dnd5e.DamageBonus));
    }

    [Fact]
    public void Magic_items_are_equippable_but_gear_and_consumables_are_not()
    {
        Assert.True(TestItems.Effective(TestItems.Attuned("Ring")).IsEquippable);
        Assert.False(TestItems.Effective(TestItems.Rope).IsEquippable);
        Assert.False(TestItems.Effective(Template("Poción", ItemCategory.Consumable, [])).IsEquippable);
    }

    [Fact]
    public void Items_without_an_equipment_category_are_equippable_when_they_do_something()
    {
        var bonus = new ItemModifier(ItemModifierKind.AbilityBonus, "str", 2);

        Assert.True(TestItems.Effective(Template("Amuleto", ItemCategory.Other, [bonus])).IsEquippable);
        Assert.True(TestItems.Effective(Template("Guantelete", ItemCategory.AdventuringGear, [bonus])).IsEquippable);
        Assert.True(EffectiveItem.Resolve(null, TestItems.Overrides(new Dnd5eItemOverrides { Modifiers = [bonus] }, "Talismán")).IsEquippable);
        Assert.True(EffectiveItem.Resolve(null, TestItems.Overrides(new Dnd5eItemOverrides { Effects = ["Luz 20 ft"] }, "Broche")).IsEquippable);
        Assert.False(EffectiveItem.Resolve(null, new ItemOverrides { Name = "Piedra" }).IsEquippable);
        Assert.False(TestItems.Effective(Template("Elixir", ItemCategory.Consumable, [bonus])).IsEquippable);
    }

    [Fact]
    public void An_item_is_active_when_equipped_and_attuned_if_it_requires_attunement()
    {
        var character = NewCharacter();
        var ring = Template("Anillo", ItemCategory.MagicItem, [], requiresAttunement: true);
        var cloak = Template("Capa", ItemCategory.MagicItem, []);
        var ringEntry = character.Character.AddItem(ring.Id, ItemOverrides.None(), 1, TestItems.Effective(ring), Now);
        var cloakEntry = character.Character.AddItem(cloak.Id, ItemOverrides.None(), 1, TestItems.Effective(cloak), Now);
        EffectiveItem Resolve(CharacterItem i) => i.TemplateId == ring.Id ? TestItems.Effective(ring) : TestItems.Effective(cloak);

        Assert.False(TestItems.Effective(cloak).IsActiveFor(cloakEntry));
        character.Character.UpdateItem(cloakEntry.Id, new ItemUpdate { Equipped = true }, Resolve, TestItems.Traits(Resolve(cloakEntry)), Now);
        character.Character.UpdateItem(ringEntry.Id, new ItemUpdate { Equipped = true }, Resolve, TestItems.Traits(Resolve(ringEntry)), Now);
        Assert.True(TestItems.Effective(cloak).IsActiveFor(cloakEntry));
        Assert.False(TestItems.Effective(ring).IsActiveFor(ringEntry));

        character.Character.UpdateItem(ringEntry.Id, new ItemUpdate { Attuned = true }, Resolve, TestItems.Traits(Resolve(ringEntry)), Now);
        Assert.True(TestItems.Effective(ring).IsActiveFor(ringEntry));
    }

    internal static string Text(ValueBreakdown breakdown)
    {
        Assert.Equal(breakdown.Total, breakdown.Parts.Sum(p => p.Value));
        return $"{breakdown.Total} = {string.Join(", ", breakdown.Parts.Select(p => $"{p.Source}:{p.Label} {p.Value}"))}";
    }

    private static EquippedGear Gear(params (ItemTemplate Template, bool Attuned)[] equipped) =>
        EquippedGear.FromEquipped(equipped.Select(e => (TestItems.Effective(e.Template), e.Attuned)));

    private static ItemTemplate Template(
        string name,
        ItemCategory category,
        IReadOnlyList<ItemModifier> modifiers,
        bool requiresAttunement = false,
        int? armorClassBase = null,
        string? damageDice = null,
        IReadOnlyList<string>? properties = null,
        string subcategory = "") =>
        ItemTemplate.CreateHomebrew(Guid.NewGuid(), new Dnd5eItemData
        {
            Name = name,
            Category = category,
            Subcategory = subcategory,
            RequiresAttunement = requiresAttunement,
            ArmorClassBase = armorClassBase,
            DamageDice = damageDice,
            Properties = properties ?? [],
            Modifiers = modifiers,
        }.ToTemplateData(), Now);
}
