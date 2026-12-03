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
    public void At_most_three_items_can_be_attuned()
    {
        var character = NewCharacter();
        var rings = Enumerable.Range(1, 4).Select(i => Attuned($"Ring {i}")).ToList();
        foreach (var ring in rings)
        {
            _templates[ring.Id] = ring;
        }

        var items = rings.Select(r => Add(character, r)).ToList();
        foreach (var item in items.Take(3))
        {
            Attune(character, item, true);
        }

        var error = Assert.Throws<DomainException>(() => Attune(character, items[3], true));

        Assert.Equal(DomainErrorKind.Conflict, error.Kind);
        Assert.Equal(Dnd5eAttunement.LimitCode, error.Code);
        Assert.Equal(3, Dnd5eAttunement.AttunedCount(character.Character));
        Attune(character, items[0], false);
        Attune(character, items[3], true);
        Assert.Equal(3, Dnd5eAttunement.AttunedCount(character.Character));
    }

    [Fact]
    public void Attuning_can_drop_another_attuned_item_in_the_same_operation()
    {
        var character = NewCharacter();
        var rings = Enumerable.Range(1, 4).Select(i => Attuned($"Ring {i}")).ToList();
        foreach (var ring in rings)
        {
            _templates[ring.Id] = ring;
        }

        var items = rings.Select(r => Add(character, r)).ToList();
        foreach (var item in items.Take(3))
        {
            Attune(character, item, true);
        }

        Attune(character, items[3], true, items[1].Id);

        Assert.Equal(3, Dnd5eAttunement.AttunedCount(character.Character));
        Assert.False(items[1].Attuned);
        Assert.True(items[3].Attuned);
        Assert.Throws<DomainException>(() => Attune(character, items[1], true, items[1].Id));
    }

    [Fact]
    public void Only_items_that_require_it_can_be_attuned()
    {
        var character = NewCharacter();
        var sword = Add(character, Longsword);

        Assert.Throws<DomainException>(() => Attune(character, sword, true));
    }

    private void Attune(Dnd5eCharacter character, CharacterItem item, bool attuned, Guid? replaceItemId = null) =>
        Dnd5eAttunement.Change(character.Character, item.Id, attuned, replaceItemId, Resolve, Now);
}
