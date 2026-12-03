using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum ConditionIssueKind
{
    OneKey,
    Entries,
    Unknown,
    Value,
    Depth,
    Size,
}

public sealed record ConditionIssue(string Path, ConditionIssueKind Kind, string? Detail = null);

public static class ConditionParser
{
    public static Condition? Parse(JsonElement element, out IReadOnlyList<ConditionIssue> issues)
    {
        var found = new List<ConditionIssue>();
        var condition = Node(element, string.Empty, found);
        if (condition is not null && found.Count == 0)
        {
            if (condition.Depth > Condition.MaxDepth)
            {
                found.Add(new ConditionIssue(string.Empty, ConditionIssueKind.Depth));
            }

            if (condition.AtomCount > Condition.MaxAtoms)
            {
                found.Add(new ConditionIssue(string.Empty, ConditionIssueKind.Size));
            }
        }

        issues = found;
        return found.Count == 0 ? condition : null;
    }

    public static Condition? TryParse(JsonElement element) => Parse(element, out var issues) is { } condition && issues.Count == 0 ? condition : null;

    public static Condition? FromJson(string json)
    {
        try
        {
            using var document = JsonDocument.Parse(json);
            return TryParse(document.RootElement);
        }
        catch (JsonException)
        {
            return null;
        }
    }

    private static Condition? Node(JsonElement element, string path, List<ConditionIssue> issues)
    {
        if (element.ValueKind != JsonValueKind.Object || element.EnumerateObject().Count() != 1)
        {
            issues.Add(new ConditionIssue(path, ConditionIssueKind.OneKey));
            return null;
        }

        var property = element.EnumerateObject().First();
        var key = property.Name;
        var at = $"{path}.{key}";
        switch (key)
        {
            case Condition.AllKey or Condition.AnyKey:
                if (property.Value.ValueKind != JsonValueKind.Array
                    || property.Value.GetArrayLength() is < Condition.MinEntries or > Condition.MaxEntries)
                {
                    issues.Add(new ConditionIssue(at, ConditionIssueKind.Entries));
                    return null;
                }

                var entries = property.Value.EnumerateArray().Select((e, i) => Node(e, $"{at}[{i}]", issues)).ToList();
                return entries.Any(e => e is null)
                    ? null
                    : key == Condition.AllKey ? Condition.All(entries!) : Condition.Any(entries!);
            case Condition.NotKey:
                return Node(property.Value, at, issues) is { } inner ? Condition.Not(inner) : null;
        }

        if (!ConditionAtoms.TryGet(key, out var atom))
        {
            issues.Add(new ConditionIssue(at, ConditionIssueKind.Unknown));
            return null;
        }

        var parsed = atom.Parse(property.Value);
        if (parsed.Value is not { } value)
        {
            issues.Add(new ConditionIssue(at, ConditionIssueKind.Value, parsed.Error));
            return null;
        }

        return Condition.Of(key, value);
    }
}
