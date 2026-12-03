using System.Text.Json;
using System.Text.Json.Serialization;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public enum ConditionNode
{
    Atom,
    All,
    Any,
    Not,
}

[JsonConverter(typeof(ConditionJsonConverter))]
public sealed class Condition : IEquatable<Condition>
{
    public const string AllKey = "all";
    public const string AnyKey = "any";
    public const string NotKey = "not";
    public const int MinEntries = 2;
    public const int MaxEntries = 8;
    public const int MaxDepth = 4;
    public const int MaxAtoms = 12;

    private string? _json;

    private Condition(ConditionNode node, string? atom, JsonElement value, IReadOnlyList<Condition> entries)
    {
        Node = node;
        Atom = atom;
        Value = value;
        Entries = entries;
    }

    public static IReadOnlyList<string> Combinators { get; } = [AllKey, AnyKey, NotKey];

    public ConditionNode Node { get; }

    public string? Atom { get; }

    public JsonElement Value { get; }

    public IReadOnlyList<Condition> Entries { get; }

    public int Depth => Node == ConditionNode.Atom ? 1 : 1 + Entries.Max(e => e.Depth);

    public int AtomCount => Node == ConditionNode.Atom ? 1 : Entries.Sum(e => e.AtomCount);

    public static Condition Of(string atom, JsonElement value)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(atom);
        return new(ConditionNode.Atom, atom, value.Clone(), []);
    }

    public static Condition Of<T>(string atom, T value) => Of(atom, JsonSerializer.SerializeToElement(value));

    public static Condition All(params IEnumerable<Condition> entries) => new(ConditionNode.All, null, default, [.. entries]);

    public static Condition Any(params IEnumerable<Condition> entries) => new(ConditionNode.Any, null, default, [.. entries]);

    public static Condition Not(Condition entry) => new(ConditionNode.Not, null, default, [entry]);

    public IEnumerable<Condition> Atoms() => Node == ConditionNode.Atom ? [this] : Entries.SelectMany(e => e.Atoms());

    public void Write(Utf8JsonWriter writer)
    {
        ArgumentNullException.ThrowIfNull(writer);
        writer.WriteStartObject();
        switch (Node)
        {
            case ConditionNode.Atom:
                writer.WritePropertyName(Atom!);
                Value.WriteTo(writer);
                break;
            case ConditionNode.Not:
                writer.WritePropertyName(NotKey);
                Entries[0].Write(writer);
                break;
            default:
                writer.WriteStartArray(Node == ConditionNode.All ? AllKey : AnyKey);
                foreach (var entry in Entries)
                {
                    entry.Write(writer);
                }

                writer.WriteEndArray();
                break;
        }

        writer.WriteEndObject();
    }

    public string ToJson()
    {
        if (_json is null)
        {
            using var stream = new MemoryStream();
            using (var writer = new Utf8JsonWriter(stream))
            {
                Write(writer);
            }

            _json = System.Text.Encoding.UTF8.GetString(stream.ToArray());
        }

        return _json;
    }

    public JsonElement ToElement()
    {
        using var document = JsonDocument.Parse(ToJson());
        return document.RootElement.Clone();
    }

    public bool Equals(Condition? other) => other is not null && string.Equals(ToJson(), other.ToJson(), StringComparison.Ordinal);

    public override bool Equals(object? obj) => Equals(obj as Condition);

    public override int GetHashCode() => ToJson().GetHashCode(StringComparison.Ordinal);

    public override string ToString() => ToJson();

    public static bool operator ==(Condition? left, Condition? right) => left is null ? right is null : left.Equals(right);

    public static bool operator !=(Condition? left, Condition? right) => !(left == right);
}

public sealed class ConditionJsonConverter : JsonConverter<Condition>
{
    public override Condition? Read(ref Utf8JsonReader reader, Type typeToConvert, JsonSerializerOptions options)
    {
        if (reader.TokenType == JsonTokenType.Null)
        {
            return null;
        }

        using var document = JsonDocument.ParseValue(ref reader);
        return ConditionParser.Parse(document.RootElement, out var issues) is { } condition && issues.Count == 0
            ? condition
            : throw new JsonException(issues.Count == 0 ? null : $"{issues[0].Path}: {issues[0].Kind}");
    }

    public override void Write(Utf8JsonWriter writer, Condition value, JsonSerializerOptions options)
    {
        ArgumentNullException.ThrowIfNull(writer);
        ArgumentNullException.ThrowIfNull(value);
        value.Write(writer);
    }
}
