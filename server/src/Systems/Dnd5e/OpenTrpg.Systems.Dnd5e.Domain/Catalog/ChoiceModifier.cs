using System.Globalization;
using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record ChoiceModifier(ItemModifierKind Kind, string? Target, int Value, Condition? Condition)
{
    public string? Formula { get; init; }

    public ScaledTable<int>? ValueTable { get; init; }

    public IReadOnlyList<string> Abilities { get; init; } = [];

    public bool AllowShield { get; init; } = true;

    public MartialArtsRule? MartialArts { get; init; }

    public IReadOnlyList<string> Tags { get; init; } = [];

    public bool Equals(ChoiceModifier? other) =>
        other is not null
        && (Kind, Target, Value, Condition, Formula, AllowShield) == (other.Kind, other.Target, other.Value, other.Condition, other.Formula, other.AllowShield)
        && Abilities.SequenceEqual(other.Abilities, StringComparer.Ordinal)
        && Tags.SequenceEqual(other.Tags, StringComparer.Ordinal)
        && Equals(ValueTable, other.ValueTable)
        && Equals(MartialArts, other.MartialArts);

    public override int GetHashCode() => HashCode.Combine(Kind, Target, Value, Condition, Formula, AllowShield, Abilities.Count);
}

public static class ModifierTargets
{
    public const string Weapon = "weapon";
    public const string Spell = "spell";
    public const string Perception = "perception";
    public const string Investigation = "investigation";
    public const string Insight = "insight";
    public const string Swim = "swim";
    public const string Climb = "climb";
    public const string Fly = "fly";
    public const string All = "all";
    public const string Heavy = "heavy";
    public const string Ranged = "ranged";

    public static IReadOnlyList<string> CriticalRange { get; } = [Weapon, Spell];

    public static IReadOnlyList<string> Passives { get; } = [Perception, Investigation, Insight];

    public static IReadOnlyList<string> Speeds { get; } = [Swim, Climb, Fly];

    public static IReadOnlyList<string> PowerAttack { get; } = [Heavy, Ranged];

    public static IReadOnlyList<string> Senses { get; } = ["blindsight", "darkvision", "tremorsense", "truesight"];

    public const int MaxSenseFeet = 1000;

    public const int MaxAttacksPerAction = 10;

    public static string SpeedLabel(string target) => target switch
    {
        Swim => "nado",
        Climb => "trepar",
        Fly => "vuelo",
        _ => target,
    };
}
