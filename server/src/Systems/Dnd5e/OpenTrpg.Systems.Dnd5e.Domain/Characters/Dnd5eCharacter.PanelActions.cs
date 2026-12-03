using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public CharacterResource AutoResource(string key) => FindAutoResource(key, key);

    public CharacterResource SpendAutoResource(string key, int amount, DateTimeOffset now)
    {
        var resource = FindAutoResource(key, key);
        if (amount > resource.Remaining)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceNameExhausted, LabelOf(resource)));
        }

        return SpendResource(resource.Id, amount, now);
    }

    public void GainAutoResource(string key, int amount, DateTimeOffset now)
    {
        var resource = FindAutoResource(key, key);
        resource.SetUsed(Math.Max(0, resource.Used - Math.Max(0, amount)));
        Touch(now);
    }

    public void UseAutoResourceRoll(string key, int value, DateTimeOffset now)
    {
        FindAutoResource(key, key).UseRoll(value);
        Touch(now);
    }

    public void RegainSpellSlot(int level, DateTimeOffset now)
    {
        if (level is < 1 or > 9)
        {
            throw DomainException.RuleViolation(Strings.SheetSlotLevelOneToNine);
        }

        if (SpellSlotsUsed(level) == 0)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetNotEnoughSlotsToRecover, level));
        }

        GetOrCreateSlot(level).SetUsed(SpellSlotsUsed(level) - 1);
        Touch(now);
    }
}
