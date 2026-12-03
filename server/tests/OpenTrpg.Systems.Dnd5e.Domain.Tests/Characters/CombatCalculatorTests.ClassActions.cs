using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Tests.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CombatCalculatorTests
{
    [Fact]
    public void Recovering_slots_respects_the_budget_and_the_highest_slot_level()
    {
        var wizard = WithResources(NewCharacter(Scores(@int: 16), [new ClassEntry("wizard", null, 20)]));
        var sheet = Sheet(wizard);
        wizard.SpendSpellSlot(1, 2, sheet.SpellSlotMax(1), Now);
        wizard.SpendSpellSlot(2, 1, sheet.SpellSlotMax(2), Now);
        wizard.SpendSpellSlot(6, 1, sheet.SpellSlotMax(6), Now);

        Assert.Throws<DomainException>(() => wizard.RecoverSpellSlots("Recovery", [2, 2], 3, 5, Now));
        Assert.Throws<DomainException>(() => wizard.RecoverSpellSlots("Recovery", [1, 1, 1], 3, 5, Now));
        Assert.Throws<DomainException>(() => wizard.RecoverSpellSlots("Recovery", [], 3, 5, Now));
        Assert.Contains("5", Assert.Throws<DomainException>(() => wizard.RecoverSpellSlots("Recovery", [6], 10, 5, Now)).Message, StringComparison.Ordinal);
        wizard.RecoverSpellSlots("Recovery", [2, 1], 3, 5, Now);

        Assert.Equal((1, 0, 1), (wizard.SpellSlotsUsed(1), wizard.SpellSlotsUsed(2), wizard.SpellSlotsUsed(6)));
    }
}
