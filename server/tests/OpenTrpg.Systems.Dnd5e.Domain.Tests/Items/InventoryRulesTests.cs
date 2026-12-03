using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Items.TestItems;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;

public partial class InventoryRulesTests
{
    private readonly Dictionary<Guid, ItemTemplate> _templates = new[] { ChainMail, Leather, Shield, Longsword, Arrow, Rope, Healing }.ToDictionary(t => t.Id);

    [Fact]
    public void Adding_an_item_belongs_to_the_campaign_of_the_character()
    {
        var character = NewCharacter();

        var item = Add(character, Longsword);

        Assert.Equal((character.Id, character.CampaignId, Longsword.Id, 1), (item.CharacterId, item.CampaignId, item.TemplateId, item.Quantity));
        Assert.Single(character.Items);
    }

    [Fact]
    public void Stackable_items_of_the_same_template_accumulate()
    {
        var character = NewCharacter();

        var first = Add(character, Arrow, 20);
        var second = Add(character, Arrow, 10);

        Assert.Same(first, second);
        Assert.Equal(30, Assert.Single(character.Items).Quantity);
    }

    [Fact]
    public void Non_stackable_or_customized_items_get_their_own_entry()
    {
        var character = NewCharacter();

        Add(character, Longsword);
        Add(character, Longsword);
        Add(character, Arrow, 5);
        Add(character, Arrow, 5, new ItemOverrides { Name = "Flecha de plata" });

        Assert.Equal(4, character.Items.Count);
        Assert.Equal([0, 1, 2, 3], character.Items.Select(i => i.SortOrder));
    }

    [Fact]
    public void Item_without_template_needs_a_name()
    {
        var character = NewCharacter();

        Assert.Throws<DomainException>(() => character.Character.AddItem(null, ItemOverrides.None(), 1, Effective(null).IsStackable, Now));
    }

    [Fact]
    public void Only_weapons_armor_and_shields_can_be_equipped()
    {
        var character = NewCharacter();
        var rope = Add(character, Rope);

        var error = Assert.Throws<DomainException>(() => Update(character, rope, new ItemUpdate { Equipped = true }));

        Assert.Equal(DomainErrorKind.RuleViolation, error.Kind);
        Assert.False(rope.Equipped);
    }

    [Fact]
    public void Equipping_another_armor_or_shield_unequips_the_previous_one()
    {
        var character = NewCharacter();
        var chain = Add(character, ChainMail);
        var leather = Add(character, Leather);
        var shield = Add(character, Shield);
        var otherShield = Add(character, Shield);
        var sword = Add(character, Longsword);

        Update(character, chain, new ItemUpdate { Equipped = true });
        Update(character, shield, new ItemUpdate { Equipped = true });
        Update(character, sword, new ItemUpdate { Equipped = true });
        Update(character, leather, new ItemUpdate { Equipped = true });
        Update(character, otherShield, new ItemUpdate { Equipped = true });

        Assert.Equal((false, true), (chain.Equipped, leather.Equipped));
        Assert.Equal((false, true), (shield.Equipped, otherShield.Equipped));
        Assert.True(sword.Equipped);
    }

    [Fact]
    public void Chain_mail_and_shield_give_armor_class_18()
    {
        var character = NewCharacter();
        character.ApplySheetEdit(new SheetEdit { BaseAbilities = Scores(dex: 14) }, Now);
        var chain = Add(character, ChainMail);
        var shield = Add(character, Shield);
        Update(character, chain, new ItemUpdate { Equipped = true });
        Update(character, shield, new ItemUpdate { Equipped = true });

        var gear = EquippedGear.FromEquipped(character.Items.Where(i => i.Equipped).Select(Resolve));

        Assert.Equal(18, Sheet(character, gear: gear).ArmorClass);
    }

    private EffectiveItem Resolve(CharacterItem item) =>
        EffectiveItem.Resolve(item.TemplateId is { } id ? _templates[id] : null, item.Overrides);

    private static CharacterItem Add(Dnd5eCharacter character, ItemTemplate template, int quantity = 1, ItemOverrides? overrides = null)
    {
        var o = overrides ?? ItemOverrides.None();
        return character.Character.AddItem(template.Id, o, quantity, Effective(template, o).IsStackable, Now);
    }

    private CharacterItem Update(Dnd5eCharacter character, CharacterItem item, ItemUpdate update) =>
        character.Character.UpdateItem(item.Id, update, Traits(Resolve(item), Resolve), Now);
}
