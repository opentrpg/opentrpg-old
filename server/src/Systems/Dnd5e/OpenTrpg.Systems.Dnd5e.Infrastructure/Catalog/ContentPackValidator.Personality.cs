using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int TableEntryMaxLength = BackgroundPersonality.EntryMaxLength;

    private const int TableMaxEntries = BackgroundPersonality.MaxEntries;

    private BackgroundPersonality? Personality(string path, PackPersonalityJson personality)
    {
        if (personality.Traits is null && personality.Ideals is null && personality.Bonds is null && personality.Flaws is null)
        {
            AddError(path, Strings.PackNeedsTable);
            return null;
        }

        var traits = TableEntries($"{path}.traits", personality.Traits);
        var ideals = TableEntries($"{path}.ideals", personality.Ideals);
        var bonds = TableEntries($"{path}.bonds", personality.Bonds);
        var flaws = TableEntries($"{path}.flaws", personality.Flaws);

        var result = new BackgroundPersonality(traits, ideals, bonds, flaws);
        return result.IsEmpty ? null : result;
    }

    private List<BackgroundTable> BackgroundTables(string path, List<PackBackgroundTableJson?>? tables)
    {
        var result = new List<BackgroundTable>();
        if (tables is null)
        {
            return result;
        }

        if (tables.Count > BackgroundTable.MaxTables)
        {
            AddError(path, string.Format(Strings.PackMaxTables, BackgroundTable.MaxTables));
            return result;
        }

        var keys = new HashSet<string>(StringComparer.Ordinal);
        ForEach(path, tables, (tablePath, table) =>
        {
            var key = TableKey($"{tablePath}.key", table.Key);
            var name = RequiredText($"{tablePath}.name", table.Name, NameMaxLength);
            var entries = TableEntries($"{tablePath}.entries", table.Entries, required: true);
            if (key is null)
            {
                return;
            }

            if (!keys.Add(key))
            {
                AddError($"{tablePath}.key", string.Format(Strings.PackBackgroundTableDuplicate, key));
                return;
            }

            if (name.Length > 0 && entries.Count > 0)
            {
                result.Add(new BackgroundTable(key, name, entries) { Localized = Nested(tablePath, table, table.Localized) });
            }
        });
        return result;
    }

    private List<BackgroundTableEntry> TableEntries(string path, List<PackTableEntryJson?>? entries, bool required = false)
    {
        if (entries is null)
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return [];
        }

        if (entries.Count is 0 or > TableMaxEntries)
        {
            AddError(path, string.Format(Strings.PackEntriesRange, TableMaxEntries));
            return [];
        }

        var result = new List<BackgroundTableEntry>();
        ForEach(path, entries, (entryPath, entry) =>
        {
            var textPath = entry.IsObject ? $"{entryPath}.text" : entryPath;
            var text = RequiredText(textPath, entry.Text, TableEntryMaxLength);
            var tags = EntryTags($"{entryPath}.tags", entry.Tags);
            if (text.Length is > 0 and <= TableEntryMaxLength)
            {
                result.Add(new BackgroundTableEntry(text, tags) { Localized = Nested(entryPath, entry, entry.Localized) });
            }
        });
        return result;
    }

    private Dictionary<string, string> EntryTags(string path, Dictionary<string, string?>? tags)
    {
        var result = new Dictionary<string, string>(StringComparer.Ordinal);
        if (tags is null)
        {
            return result;
        }

        if (tags.Count > BackgroundTableEntry.MaxTags)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, BackgroundTableEntry.MaxTags));
            return result;
        }

        foreach (var (rawKey, rawValue) in tags)
        {
            var key = rawKey.Trim();
            if (key.Length is 0 or > BackgroundTableEntry.TagKeyMaxLength || !IndexPattern().IsMatch(key))
            {
                AddError($"{path}.{rawKey}", string.Format(Strings.PackKeyLowercaseMax, BackgroundTableEntry.TagKeyMaxLength));
                continue;
            }

            var value = RequiredText($"{path}.{key}", rawValue, ShortTextMaxLength);
            if (value.Length is > 0 and <= ShortTextMaxLength)
            {
                result[key] = value;
            }
        }

        return result;
    }

    private string? TableKey(string path, string? value)
    {
        var key = value?.Trim();
        if (string.IsNullOrEmpty(key))
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        if (key.Length > RollTable.KeyMaxLength || !IndexPattern().IsMatch(key))
        {
            AddError(path, string.Format(Strings.PackKeyLowercaseMax, RollTable.KeyMaxLength));
            return null;
        }

        return key;
    }
}
