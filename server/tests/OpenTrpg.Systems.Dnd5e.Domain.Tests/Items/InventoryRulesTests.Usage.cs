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
    [Fact]
    public void Using_a_consumable_subtracts_quantity_and_removes_it_at_zero()
    {
        var character = NewCharacter();
        var potion = Add(character, Healing, 2);

        Assert.Same(potion, character.Character.UseItem(potion.Id, 1, Effective(Healing).IsConsumable, Now));
        Assert.Equal(1, potion.Quantity);
        Assert.Null(character.Character.UseItem(potion.Id, 1, Effective(Healing).IsConsumable, Now));
        Assert.Empty(character.Items);
    }

    [Fact]
    public void Using_an_item_with_charges_spends_charges_and_keeps_it()
    {
        var character = NewCharacter();
        var wand = character.Character.AddItem(null, new ItemOverrides { Name = "Varita" }, 1, Effective(null, new ItemOverrides { Name = "Varita" }).IsStackable, Now);
        Update(character, wand, new ItemUpdate { SetCharges = true, Charges = 3 });

        character.Character.UseItem(wand.Id, 2, Effective(null).IsConsumable, Now);

        Assert.Equal((1, 3), (wand.Charges, wand.ChargesMax));
        Assert.Throws<DomainException>(() => character.Character.UseItem(wand.Id, 2, Effective(null).IsConsumable, Now));
        Assert.Throws<DomainException>(() => Update(character, wand, new ItemUpdate { SetCharges = true, Charges = 4 }));
        Assert.Single(character.Items);
    }

    [Fact]
    public void Using_a_non_consumable_without_charges_is_rejected()
    {
        var character = NewCharacter();
        var sword = Add(character, Longsword);

        Assert.Throws<DomainException>(() => character.Character.UseItem(sword.Id, 1, Effective(Longsword).IsConsumable, Now));
    }

    [Fact]
    public void Removing_units_and_whole_entries()
    {
        var character = NewCharacter();
        var arrows = Add(character, Arrow, 20);

        character.Character.RemoveItem(arrows.Id, 5, Now);
        Assert.Equal(15, arrows.Quantity);
        Assert.Throws<DomainException>(() => character.Character.RemoveItem(arrows.Id, 16, Now));
        character.Character.RemoveItem(arrows.Id, null, Now);
        Assert.Empty(character.Items);
        Assert.Equal(DomainErrorKind.NotFound, Assert.Throws<DomainException>(() => character.Character.RemoveItem(arrows.Id, null, Now)).Kind);
    }

    [Fact]
    public void Money_never_goes_below_zero_and_changes_bump_the_version()
    {
        var character = NewCharacter();
        var version = character.Character.Version;

        character.Character.AdjustMoney(500, Now);
        character.Character.AdjustMoney(-200, Now);

        Assert.Equal(300, character.Character.Money);
        Assert.Throws<DomainException>(() => character.Character.AdjustMoney(-301, Now));
        Assert.Equal(300, character.Character.Money);
        Assert.Throws<DomainException>(() => character.Character.AdjustMoney(Character.MaxMoney, Now));
        Assert.Equal(version + 2, character.Character.Version);
    }
}
