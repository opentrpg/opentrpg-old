using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void RollTables(List<PackRollTableJson?>? tables, ContentPackRows rows, Dictionary<string, string> packSubclasses)
    {
        var keys = new HashSet<string>(StringComparer.Ordinal);
        ForEach("rollTables", tables, (path, table) =>
        {
            var key = TableKey($"{path}.key", table.Key);
            if (key is not null && !keys.Add(key))
            {
                AddError($"{path}.key", string.Format(Strings.PackTableDuplicate, key));
                key = null;
            }

            var name = RequiredText($"{path}.name", table.Name, NameMaxLength);
            var faces = RollTable.Faces(table.Dice);
            if (faces is null)
            {
                AddError($"{path}.dice", string.Format(Strings.PackDiceNotSupported, string.Join(", ", RollTable.AllowedDice.Select(d => $"\"d{d}\""))));
            }

            var (classIndex, subclassIndex) = RollTableOwner(path, table, packSubclasses);
            var entries = faces is { } f ? RollTableEntries($"{path}.entries", table.Entries, f) : null;
            if (key is null || name.Length == 0 || faces is null || entries is null)
            {
                return;
            }

            rows.RollTables.Add(new RollTable
            {
                Source = _id,
                Key = key,
                Name = name,
                LocalizedJson = Localized(path, table, table.Localized),
                Dice = $"d{faces}",
                ClassIndex = classIndex,
                SubclassIndex = subclassIndex,
                EntriesJson = RollTable.SerializeEntries(entries),
                ProvenanceJson = Provenance(path, table.Provenance),
            });
        });
    }

    private (string? ClassIndex, string? SubclassIndex) RollTableOwner(string path, PackRollTableJson table, Dictionary<string, string> packSubclasses)
    {
        var classIndex = table.ClassIndex?.Trim();
        if (string.IsNullOrEmpty(classIndex))
        {
            classIndex = null;
        }
        else if (!_classes.ContainsKey(classIndex))
        {
            AddError($"{path}.classIndex", string.Format(Strings.PackClassNotInCatalog, classIndex));
            classIndex = null;
        }

        var subclassIndex = table.SubclassIndex?.Trim();
        if (string.IsNullOrEmpty(subclassIndex))
        {
            return (classIndex, null);
        }

        string? subclassClass = null;
        if (packSubclasses.TryGetValue(subclassIndex, out var own) || _context.SrdSubclasses.TryGetValue(subclassIndex, out own))
        {
            subclassClass = own;
        }
        else if (_context.PackSubclasses?.TryGetValue(subclassIndex, out var other) == true && other.Source != _id)
        {
            subclassClass = other.ClassIndex;
        }

        if (subclassClass is null)
        {
            AddError($"{path}.subclassIndex", string.Format(Strings.PackSubclassNotFoundAnywhere, subclassIndex));
            return (classIndex, null);
        }

        if (table.ClassIndex?.Trim() is { Length: > 0 } given && given != subclassClass)
        {
            AddError($"{path}.subclassIndex", string.Format(Strings.PackSubclassOtherClass, subclassIndex, subclassClass, given));
        }

        return (subclassClass, subclassIndex);
    }

    private List<RollTableEntry>? RollTableEntries(string path, List<PackRollTableEntryJson?>? entries, int faces)
    {
        if (entries is null || entries.Count == 0)
        {
            AddError(path, Strings.PackAtLeastOneEntry);
            return null;
        }

        var errors = _errors.Count;
        var result = new List<(RollTableEntry Entry, string Path)>();
        ForEach(path, entries, (entryPath, entry) =>
        {
            var from = RequiredInt($"{entryPath}.from", entry.From, 1, faces);
            var to = entry.To is null ? from : OptionalInt($"{entryPath}.to", entry.To, 1, faces);
            var text = RequiredText($"{entryPath}.text", entry.Text, RollTable.EntryMaxLength);
            if (from is { } a && to is { } b && a > b)
            {
                AddError($"{entryPath}.to", string.Format(Strings.PackNotLessThanFrom, a));
            }
            else if (from is { } f && to is { } t && text.Length > 0)
            {
                result.Add((new RollTableEntry(f, t, text) { Localized = Nested(entryPath, entry, entry.Localized) }, entryPath));
            }
        });

        if (_errors.Count > errors)
        {
            return null;
        }

        var next = 1;
        foreach (var (entry, entryPath) in result.OrderBy(r => r.Entry.From).ThenBy(r => r.Entry.To))
        {
            if (entry.From < next)
            {
                AddError(entryPath, string.Format(Strings.PackRangeOverlap, Range(entry)));
                return null;
            }

            if (entry.From > next)
            {
                AddError(path, string.Format(Strings.PackRollsMissing, Range(new RollTableEntry(next, entry.From - 1, string.Empty)), faces));
                return null;
            }

            next = entry.To + 1;
        }

        if (next <= faces)
        {
            AddError(path, string.Format(Strings.PackRollsMissing, Range(new RollTableEntry(next, faces, string.Empty)), faces));
            return null;
        }

        return result.Select(r => r.Entry).ToList();
    }

    private static string Range(RollTableEntry entry) => entry.From == entry.To ? $"{entry.From}" : $"{entry.From}-{entry.To}";
}
