using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ConditionText
{
    public static string? Describe(Condition? condition) => condition is null ? null : Text(condition, nested: false);

    public static string Join(IReadOnlyList<string> parts, string conjunction) => parts.Count switch
    {
        0 => string.Empty,
        1 => parts[0],
        _ => $"{string.Join(", ", parts.Take(parts.Count - 1))} {conjunction} {parts[^1]}",
    };

    public static JsonNode Schema()
    {
        var self = new JsonObject { ["$ref"] = "#/$defs/Condition" };
        JsonNode List() => new JsonObject
        {
            ["type"] = "array",
            ["minItems"] = Condition.MinEntries,
            ["maxItems"] = Condition.MaxEntries,
            ["items"] = self.DeepClone(),
        };
        var properties = new JsonObject
        {
            [Condition.AllKey] = List(),
            [Condition.AnyKey] = List(),
            [Condition.NotKey] = self.DeepClone(),
        };
        foreach (var atom in ConditionAtoms.All)
        {
            properties[atom.Key] = atom.Schema();
        }

        return new JsonObject
        {
            ["type"] = "object",
            ["minProperties"] = 1,
            ["maxProperties"] = 1,
            ["properties"] = properties,
            ["additionalProperties"] = false,
        };
    }

    private static string Text(Condition condition, bool nested)
    {
        switch (condition.Node)
        {
            case ConditionNode.Atom:
                return Atom(condition, negated: false);
            case ConditionNode.Not when condition.Entries[0].Node == ConditionNode.Atom:
                return Atom(condition.Entries[0], negated: true);
            case ConditionNode.Not:
                return string.Format(Strings.ConditionTextNot, Text(condition.Entries[0], nested: false));
            default:
                var conjunction = condition.Node == ConditionNode.All ? Strings.CatalogConjunctionAnd : Strings.CatalogConjunctionOr;
                var joined = Join([.. condition.Entries.Select(e => Text(e, nested: true))], conjunction);
                return nested ? $"({joined})" : joined;
        }
    }

    private static string Atom(Condition atom, bool negated)
    {
        var definition = ConditionAtoms.TryGet(atom.Atom!, out var found) ? found : null;
        if (definition?.Describe(atom.Value, negated) is { } text)
        {
            return text;
        }

        var plain = definition?.Describe(atom.Value, false) ?? atom.ToJson();
        return negated ? string.Format(Strings.ConditionTextNot, plain) : plain;
    }
}
