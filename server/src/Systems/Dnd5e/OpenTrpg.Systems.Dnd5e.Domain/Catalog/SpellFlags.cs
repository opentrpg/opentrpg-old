namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

/// <summary>
/// Normalization of the concentration and ritual flags of a spell (phase 38): packs write them as booleans or only in
/// the text of the duration and the casting time. The UI always receives both booleans.
/// </summary>
public static class SpellFlags
{
    /// <summary>Longest trigger of a spell, feature, feat or option (content packs).</summary>
    public const int TriggerMaxLength = 160;

    /// <summary>The flag, or a duration that starts with "Concentration" ("Concentration, up to 1 minute").</summary>
    public static bool Concentration(bool flag, string? duration) =>
        flag || (duration is not null && duration.TrimStart().StartsWith("concentration", StringComparison.OrdinalIgnoreCase));

    /// <summary>The flag, or a casting time that says "ritual" ("1 minute (ritual)").</summary>
    public static bool Ritual(bool flag, string? castingTime) =>
        flag || (castingTime is not null && castingTime.Contains("ritual", StringComparison.OrdinalIgnoreCase));
}
