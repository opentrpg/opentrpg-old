using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Requirements;

public static class RequirementStates
{
    public const string Met = "met";

    public const string Unmet = "unmet";

    public const string Judged = "judged";

    public const string Unknown = "unknown";

    public static IReadOnlyList<string> All { get; } = [Met, Unmet, Judged, Unknown];
}

public sealed record RequirementDto(string Label, string State)
{
    public string? Reason { get; init; }

    public string? Source { get; init; }

    public static RequirementDto Met(string label, string? source = null) => new(label, RequirementStates.Met) { Source = source };

    public static RequirementDto Unmet(string label, string? reason = null, string? source = null) =>
        new(label, RequirementStates.Unmet) { Reason = string.IsNullOrWhiteSpace(reason) ? null : reason, Source = source };

    public static RequirementDto Judged(string label, string? source = null) => new(label, RequirementStates.Judged) { Source = source };

    public static RequirementDto Unknown(string label, string? source = null) => new(label, RequirementStates.Unknown) { Source = source };

    public static RequirementDto Evaluated(string label, bool met, string? reason = null, string? source = null) =>
        met ? Met(label, source) : Unmet(label, reason, source);
}

public sealed record ElementUsesDto(int Current, int Max, string Recharge)
{
    public string? RechargeText { get; init; }

    public ValueBreakdown? MaxBreakdown { get; init; }
}

public interface IConditionedElement
{
    IReadOnlyList<RequirementDto> Requirements { get; }

    string? Trigger { get; }

    ElementUsesDto? Uses { get; }
}

public static class ElementConditions
{
    public const int TriggerMaxLength = 160;

    public static string? Trigger(string? text)
    {
        if (string.IsNullOrWhiteSpace(text))
        {
            return null;
        }

        var line = string.Join(' ', text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        return line.Length <= TriggerMaxLength ? line : line[..(TriggerMaxLength - 1)].TrimEnd() + "…";
    }

    public static bool IsAvailable(IEnumerable<RequirementDto> requirements) =>
        !requirements.Any(r => r.State == RequirementStates.Unmet);

    public static string Overall(IEnumerable<RequirementDto> requirements)
    {
        var states = requirements.Select(r => r.State).ToHashSet(StringComparer.Ordinal);
        return states.Contains(RequirementStates.Unmet) ? RequirementStates.Unmet
            : states.Contains(RequirementStates.Unknown) ? RequirementStates.Unknown
            : states.Contains(RequirementStates.Judged) ? RequirementStates.Judged
            : RequirementStates.Met;
    }
}
