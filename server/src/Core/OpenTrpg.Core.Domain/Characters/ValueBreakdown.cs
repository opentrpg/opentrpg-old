using System.Text.Json.Serialization;

namespace OpenTrpg.Core.Domain.Characters;

public sealed record BreakdownPart(string Source, string Label, int Value)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Condition { get; init; }
}

public sealed record ValueBreakdown(int Total, IReadOnlyList<BreakdownPart> Parts);
