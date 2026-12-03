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
        var bonds = TableEntries($"{path}.bonds", personality.Bonds);
        var flaws = TableEntries($"{path}.flaws", personality.Flaws);

        var ideals = new List<BackgroundIdeal>();
        if (personality.Ideals is { } list)
        {
            if (list.Count is 0 or > TableMaxEntries)
            {
                AddError($"{path}.ideals", string.Format(Strings.PackEntriesRange, TableMaxEntries));
            }
            else
            {
                ForEach($"{path}.ideals", list, (idealPath, ideal) =>
                {
                    var text = RequiredText($"{idealPath}.text", ideal.Text, TableEntryMaxLength);
                    var alignment = NullableText($"{idealPath}.alignment", ideal.Alignment, ShortTextMaxLength);
                    if (text.Length > 0)
                    {
                        ideals.Add(new BackgroundIdeal(text, alignment));
                    }
                });
            }
        }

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
                result.Add(new BackgroundTable(key, name, entries));
            }
        });
        return result;
    }

    private List<string> TableEntries(string path, List<string?>? entries, bool required = false)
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

        var result = new List<string>();
        ForEachText(path, entries, (entryPath, text) =>
        {
            if (text.Length > TableEntryMaxLength)
            {
                AddError(entryPath, string.Format(Strings.PackMaxCharacters, TableEntryMaxLength));
            }
            else
            {
                result.Add(text);
            }
        });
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
