using System.Globalization;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private (int[] Slots, int? Cantrips, int? Spells) LevelSpellcasting(string path, PackClassLevelJson level, bool? allowed)
    {
        var slots = new int[ClassLevel.SpellSlotLevels];
        if (level.SpellSlots is null && level.CantripsKnown is null && level.SpellsKnown is null)
        {
            return (slots, null, null);
        }

        if (allowed != true)
        {
            if (allowed == false)
            {
                AddError(path, Strings.PackSpellTablesNeedAbility);
            }

            return (slots, null, null);
        }

        if (level.SpellSlots is { } row)
        {
            if (row.Count is < 1 or > ClassLevel.SpellSlotLevels)
            {
                AddError($"{path}.spellSlots", Strings.PackSpellSlotCountsRange);
            }
            else
            {
                for (var i = 0; i < row.Count; i++)
                {
                    slots[i] = RequiredInt($"{path}.spellSlots[{i}]", row[i], 0, 9) ?? 0;
                }
            }
        }

        return (slots, OptionalInt($"{path}.cantripsKnown", level.CantripsKnown, 0, 10), OptionalInt($"{path}.spellsKnown", level.SpellsKnown, 0, 30));
    }

    private readonly record struct ClassCasting(
        string Ability,
        ClassSpellcastingInfo Info,
        IReadOnlyDictionary<int, IReadOnlyList<int>> Slots,
        IReadOnlyDictionary<int, int> Cantrips,
        IReadOnlyDictionary<int, int> Spells);

    private static void AddKnown(Dictionary<int, int> table, int level, int? amount)
    {
        if (amount is { } value)
        {
            table[level] = value;
        }
    }

    private readonly record struct KnownTables(IReadOnlyDictionary<int, int> Cantrips, IReadOnlyDictionary<int, int> Spells, bool KnowsSpells);

    private static IReadOnlyList<int> SlotsAt(ClassCasting casting, int level) => casting.Info.Progression switch
    {
        ClassSpellcastingInfo.Full => SpellSlotTables.ProgressionSlots(1, level),
        ClassSpellcastingInfo.Half => SpellSlotTables.ProgressionSlots(2, level),
        ClassSpellcastingInfo.Third => SpellSlotTables.ProgressionSlots(3, level),
        ClassSpellcastingInfo.Pact when casting.Slots.Count == 0 => PactSlots(level),
        _ => casting.Slots.Where(s => s.Key <= level).OrderByDescending(s => s.Key).Select(s => s.Value).FirstOrDefault()
            ?? new int[ClassLevel.SpellSlotLevels],
    };

    private Dictionary<int, IReadOnlyList<int>> SlotTable(string path, Dictionary<string, List<int?>?> table)
    {
        var slots = new Dictionary<int, IReadOnlyList<int>>();
        foreach (var (key, row) in table)
        {
            if (!int.TryParse(key, NumberStyles.None, CultureInfo.InvariantCulture, out var level) || level is < 1 or > MaxLevels)
            {
                AddError($"{path}.{key}", Strings.PackKeyMustBeClassLevel);
                continue;
            }

            if (row is not { Count: >= 1 and <= ClassLevel.SpellSlotLevels })
            {
                AddError($"{path}.{key}", Strings.PackSpellSlotCountsRange);
                continue;
            }

            var values = new int[ClassLevel.SpellSlotLevels];
            for (var i = 0; i < row.Count; i++)
            {
                if (RequiredInt($"{path}.{key}[{i}]", row[i], 0, 9) is { } count)
                {
                    values[i] = count;
                }
            }

            slots[level] = values;
        }

        return slots;
    }
}
