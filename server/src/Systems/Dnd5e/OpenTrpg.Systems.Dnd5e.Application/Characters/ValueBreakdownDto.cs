using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record BreakdownPartDto(string Source, string Label, int Value)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Condition { get; init; }
}

public sealed record ValueBreakdownDto(int Total, IReadOnlyList<BreakdownPartDto> Parts)
{
    public static ValueBreakdownDto From(ValueBreakdown breakdown) =>
        new(breakdown.Total, breakdown.Parts.Select(p => new BreakdownPartDto(p.Source, p.Label, p.Value) { Condition = p.Condition }).ToList());
}
