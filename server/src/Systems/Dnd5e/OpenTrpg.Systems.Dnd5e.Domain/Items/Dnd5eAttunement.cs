using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Items;

public static class Dnd5eAttunement
{
    public const int MaxAttunedItems = 3;

    public const string LimitCode = "attunement-limit";

    public static int AttunedCount(Character character)
    {
        ArgumentNullException.ThrowIfNull(character);
        return character.Items.Count(i => i.Attuned);
    }

    public static void Change(Character character, Guid itemId, bool? attuned, Guid? replaceItemId, Func<CharacterItem, EffectiveItem> resolve, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(resolve);

        var item = character.FindItem(itemId);
        CharacterItem? released = null;
        if (replaceItemId is { } replaceId)
        {
            if (attuned != true)
            {
                throw DomainException.RuleViolation(Strings.CharacterAttuneDropOnlyWhenAttuning);
            }

            released = character.FindItem(replaceId);
            if (!released.Attuned || released.Id == item.Id)
            {
                throw DomainException.RuleViolation(Strings.CharacterAttuneDropNotAttuned);
            }
        }

        if (attuned == true && !item.Attuned)
        {
            if (!resolve(item).Dnd5e.RequiresAttunement)
            {
                throw DomainException.RuleViolation(Strings.CharacterItemNoAttunement);
            }

            if (AttunedCount(character) - (released is null ? 0 : 1) >= MaxAttunedItems)
            {
                throw DomainException.Conflict(string.Format(Strings.CharacterAttunementLimit, MaxAttunedItems), LimitCode);
            }
        }

        if (released is not null && !item.Attuned)
        {
            character.SetItemSystemState(released.Id, released.WithAttuned(false), now);
        }

        if (attuned is { } value && value != item.Attuned)
        {
            character.SetItemSystemState(item.Id, item.WithAttuned(value), now);
        }
    }
}
