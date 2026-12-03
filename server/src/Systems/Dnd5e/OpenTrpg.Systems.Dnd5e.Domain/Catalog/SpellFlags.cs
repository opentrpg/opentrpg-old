namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class SpellFlags
{
    public const int TriggerMaxLength = 160;

    public static bool Concentration(bool flag, string? duration) =>
        flag || (duration is not null && duration.TrimStart().StartsWith("concentration", StringComparison.OrdinalIgnoreCase));

    public static bool Ritual(bool flag, string? castingTime) =>
        flag || (castingTime is not null && castingTime.Contains("ritual", StringComparison.OrdinalIgnoreCase));
}
