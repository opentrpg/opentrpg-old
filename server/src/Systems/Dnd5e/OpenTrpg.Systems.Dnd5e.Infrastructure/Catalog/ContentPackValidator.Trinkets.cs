using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void Trinkets(List<PackTrinketJson?>? trinkets, ContentPackRows rows)
    {
        var rolls = new HashSet<int>();
        ForEach("trinkets", trinkets, (path, trinket) =>
        {
            var roll = RequiredInt($"{path}.roll", trinket.Roll, TrinketEntry.MinRoll, TrinketEntry.MaxRoll);
            var item = RequiredText($"{path}.item", trinket.Item, IndexMaxLength);
            if (roll is { } r && !rolls.Add(r))
            {
                AddError($"{path}.roll", string.Format(Strings.PackTrinketRollRepeated, r));
                return;
            }

            if (roll is null || item.Length == 0)
            {
                return;
            }

            _itemReferences.Add(($"{path}.item", item, false));
            rows.Trinkets.Add(new TrinketEntry { Source = _id, Roll = roll.Value, ItemIndex = item });
        });
    }
}
