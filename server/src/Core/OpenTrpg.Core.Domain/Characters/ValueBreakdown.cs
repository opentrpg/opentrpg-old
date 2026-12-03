namespace OpenTrpg.Core.Domain.Characters;

public sealed record BreakdownPart(string Source, string Label, int Value);

public sealed record ValueBreakdown(int Total, IReadOnlyList<BreakdownPart> Parts);
