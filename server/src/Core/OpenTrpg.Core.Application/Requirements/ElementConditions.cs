using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Requirements;

/// <summary>
/// States of a <see cref="RequirementDto"/> (phase 38, ADR 0010). Every game system fills them; the app shows the four
/// distinguishably without color: met (mark), unmet ("Falta: …"), judged ("Lo decide el DM") and unknown ("Sin datos").
/// </summary>
public static class RequirementStates
{
    /// <summary>The server evaluated it and the character meets it.</summary>
    public const string Met = "met";

    /// <summary>The server evaluated it and the character does not meet it (<see cref="RequirementDto.Reason"/> says why).</summary>
    public const string Unmet = "unmet";

    /// <summary>Narrative: only in prose, nobody can evaluate it; the DM or the table decides.</summary>
    public const string Judged = "judged";

    /// <summary>Not enough data to evaluate it (never shown as unmet).</summary>
    public const string Unknown = "unknown";

    public static IReadOnlyList<string> All { get; } = [Met, Unmet, Judged, Unknown];
}

/// <summary>
/// One condition of an element the app shows in a card (feature, feat, option, spell, item, action).
/// </summary>
/// <param name="Label">Short Spanish text: "Nivel 5", "Fuerza 13 o Destreza 13", "Conocer «Prestidigitación»".</param>
/// <param name="State">One of <see cref="RequirementStates"/>.</param>
public sealed record RequirementDto(string Label, string State)
{
    /// <summary>Only with <see cref="RequirementStates.Unmet"/>: what the character has ("Tienes 3").</summary>
    public string? Reason { get; init; }

    /// <summary>Where the requirement comes from ("Paquete X · Subclase Y"), so that every value is explained.</summary>
    public string? Source { get; init; }

    public static RequirementDto Met(string label, string? source = null) => new(label, RequirementStates.Met) { Source = source };

    public static RequirementDto Unmet(string label, string? reason = null, string? source = null) =>
        new(label, RequirementStates.Unmet) { Reason = string.IsNullOrWhiteSpace(reason) ? null : reason, Source = source };

    public static RequirementDto Judged(string label, string? source = null) => new(label, RequirementStates.Judged) { Source = source };

    public static RequirementDto Unknown(string label, string? source = null) => new(label, RequirementStates.Unknown) { Source = source };

    /// <summary>Met or unmet depending on <paramref name="met"/>; the reason only travels when unmet.</summary>
    public static RequirementDto Evaluated(string label, bool met, string? reason = null, string? source = null) =>
        met ? Met(label, source) : Unmet(label, reason, source);
}

/// <summary>Uses of an element with limited uses: what is left, the maximum with its breakdown and when they come back.</summary>
/// <param name="Current">Uses left.</param>
/// <param name="Max">Calculated maximum.</param>
/// <param name="Recharge">System id of the recharge ("ShortRest", "LongRest"...).</param>
public sealed record ElementUsesDto(int Current, int Max, string Recharge)
{
    /// <summary>How <see cref="Max"/> was obtained ("CAR +3, mitad de nivel +2"); null when it is a fixed number.</summary>
    public ValueBreakdown? MaxBreakdown { get; init; }
}

/// <summary>
/// What a card DTO carries besides its own fields (phase 38): its requirements, the one-line trigger and its uses.
/// Defined by the core; each game system fills it in its module.
/// </summary>
public interface IConditionedElement
{
    IReadOnlyList<RequirementDto> Requirements { get; }

    /// <summary>When it activates, in one line of at most <see cref="ElementConditions.TriggerMaxLength"/> characters.</summary>
    string? Trigger { get; }

    ElementUsesDto? Uses { get; }
}

/// <summary>Helpers of the contract shared by every game system.</summary>
public static class ElementConditions
{
    public const int TriggerMaxLength = 160;

    /// <summary>
    /// The trigger as one line (whitespace collapsed) of at most <see cref="TriggerMaxLength"/> characters (cut with an
    /// ellipsis), or null when there is none.
    /// </summary>
    public static string? Trigger(string? text)
    {
        if (string.IsNullOrWhiteSpace(text))
        {
            return null;
        }

        var line = string.Join(' ', text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        return line.Length <= TriggerMaxLength ? line : line[..(TriggerMaxLength - 1)].TrimEnd() + "…";
    }

    /// <summary>Usable now: no requirement is unmet (judged and unknown ones do not block).</summary>
    public static bool IsAvailable(IEnumerable<RequirementDto> requirements) =>
        !requirements.Any(r => r.State == RequirementStates.Unmet);

    /// <summary>
    /// The state of a whole list: unmet if any is, else unknown if any is, else judged if any is, else met (also when
    /// the list is empty).
    /// </summary>
    public static string Overall(IEnumerable<RequirementDto> requirements)
    {
        var states = requirements.Select(r => r.State).ToHashSet(StringComparer.Ordinal);
        return states.Contains(RequirementStates.Unmet) ? RequirementStates.Unmet
            : states.Contains(RequirementStates.Unknown) ? RequirementStates.Unknown
            : states.Contains(RequirementStates.Judged) ? RequirementStates.Judged
            : RequirementStates.Met;
    }
}
