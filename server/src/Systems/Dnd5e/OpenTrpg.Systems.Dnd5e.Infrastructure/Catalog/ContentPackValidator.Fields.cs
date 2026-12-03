using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void ForEach<T>(string path, List<T?>? list, Action<string, T> action)
        where T : class
    {
        if (list is null)
        {
            return;
        }

        if (list.Count > MaxListEntries)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, MaxListEntries));
            return;
        }

        for (var i = 0; i < list.Count; i++)
        {
            if (list[i] is { } entry)
            {
                action($"{path}[{i}]", entry);
            }
            else
            {
                AddError($"{path}[{i}]", Strings.PackEntryNull);
            }
        }
    }

    private void ForEachText(string path, List<string?>? list, Action<string, string> action)
    {
        if (list is null)
        {
            return;
        }

        if (list.Count > MaxListEntries)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, MaxListEntries));
            return;
        }

        for (var i = 0; i < list.Count; i++)
        {
            var value = list[i]?.Trim();
            if (string.IsNullOrEmpty(value))
            {
                AddError($"{path}[{i}]", Strings.PackValueEmpty);
            }
            else
            {
                action($"{path}[{i}]", value);
            }
        }
    }

    private string? Index(string path, string table, string? value)
    {
        var index = value?.Trim();
        if (string.IsNullOrEmpty(index))
        {
            AddError(path, Strings.PackRequiredField);
            return null;
        }

        if (index.Length > IndexMaxLength)
        {
            AddError(path, string.Format(Strings.PackMaxCharacters, IndexMaxLength));
            return null;
        }

        if (!IndexPattern().IsMatch(index))
        {
            AddError(path, Strings.PackKeyLowercaseChars);
            return null;
        }

        if (!IsBasePack && (!index.StartsWith($"{_id}-", StringComparison.Ordinal) || index.Length == _id.Length + 1))
        {
            AddError(path, string.Format(Strings.PackIndexPrefix, _id));
            return null;
        }

        return Record(table, index, path) ? index : null;
    }

    private bool Record(string table, string index, string path)
    {
        if (!_seen.TryGetValue(table, out var seen))
        {
            seen = new HashSet<string>(StringComparer.Ordinal);
            _seen[table] = seen;
            IndexPaths[table] = new Dictionary<string, string>(StringComparer.Ordinal);
        }

        if (!seen.Add(index))
        {
            AddError(path, string.Format(Strings.PackIndexDuplicate, index));
            return false;
        }

        IndexPaths[table][index] = path;
        return true;
    }

    private string RequiredText(string path, string? value, int maxLength, TextKind kind = TextKind.Plain)
    {
        var text = value?.Trim() ?? string.Empty;
        if (text.Length == 0)
        {
            AddError(path, Strings.PackRequiredField);
        }
        else if (text.Length > maxLength)
        {
            AddError(path, string.Format(Strings.PackMaxCharacters, maxLength));
        }

        CheckText(path, text, kind);
        return text;
    }
}
