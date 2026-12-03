namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class ClassResourceRules
{
    public const int Unlimited = 999;

    public const string Rage = "rage";
    public const string BardicInspiration = "bardic-inspiration";
    public const string ChannelDivinity = "channel-divinity";
    public const string WildShape = "wild-shape";
    public const string SecondWind = "second-wind";
    public const string ActionSurge = "action-surge";
    public const string Indomitable = "indomitable";
    public const string Ki = "ki";
    public const string LayOnHands = "lay-on-hands";
    public const string SorceryPoints = "sorcery-points";
    public const string ArcaneRecovery = "arcane-recovery";
    public const string NaturalRecovery = "natural-recovery";

    public const int NaturalRecoveryMinLevel = 2;

    public static bool IsCircleOfTheLand(string? subclassIndex) =>
        subclassIndex is not null
        && (subclassIndex == "land" || subclassIndex.StartsWith("circle-of-the-land", StringComparison.Ordinal));
}
