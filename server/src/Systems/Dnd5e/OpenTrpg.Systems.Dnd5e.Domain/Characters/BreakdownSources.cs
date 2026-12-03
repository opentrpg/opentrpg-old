using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class BreakdownSources
{
    public const string Base = "base";
    public const string Race = "race";
    public const string Subrace = "subrace";
    public const string Background = "background";
    public const string Ability = "ability";
    public const string Proficiency = "proficiency";
    public const string Expertise = "expertise";
    public const string Class = "class";
    public const string Armor = "armor";
    public const string Shield = "shield";
    public const string Item = "item";
    public const string Override = "override";
    public const string Feature = "feature";
    public const string Entity = "entity";
}

public static class BreakdownLabels
{
    public static string BaseScore => Strings.SheetSourceBaseScore;

    public static string Race => Strings.SheetSourceRace;

    public static string Subrace => Strings.SheetSourceSubrace;

    public static string Chosen => Strings.SheetLabelChoice;

    public static string Background => Strings.SheetSourceBackground;

    public static string Proficiency => Strings.SheetSourceProficiency;

    public static string Expertise => Strings.SheetSourceExpertise;

    public static string Base => Strings.SheetSourceBase;

    public static string Unarmored => Strings.SheetSourceUnarmored;

    public static string Armor => Strings.SheetSourceArmor;

    public static string Shield => Strings.SheetSourceShield;

    public static string BaseSpeed => Strings.SheetSourceBaseSpeed;

    public static string ScoreLimit => Strings.SheetSourceScoreLimit;

    public static string Minimum => Strings.SheetSourceMinimumZero;

    public static string ManualAdjustment => Strings.SheetSourceManualAdjustment;

    public static string ImprovementLimit => Strings.SheetSourceImprovementLimit;

    public static string ClassLevel => Strings.SheetSourceClassLevel;

    public static string HalfClassLevel => Strings.SheetSourceHalfClassLevel;

    public static string UsesLimit => Strings.SheetSourceUsesLimit;

    public static string CharacterLevel => Strings.SheetSourceCharacterLevel;

    public static string HalfCharacterLevel => Strings.SheetSourceHalfCharacterLevel;

    public static string WalkingSpeed => Strings.SheetSourceWalkingSpeed;

    public static string Size => Strings.SheetSourceSize;

    public static string AbilityMax(int max, string origin) => string.Format(Strings.SheetSourceAbilityMax, max, origin);

    public static string ImprovementLimitOf(int max) => string.Format(Strings.SheetSourceImprovementLimitOf, max);

    public static string ArmorStrength(string armor, int strength) => string.Format(Strings.SheetSourceArmorStrength, armor, strength);

    public static string MinimumOf(int minimum) => string.Format(Strings.SheetSourceMinimumOf, minimum);

    public static string ByLevel(string label, int level) => string.Format(Strings.SheetSourceByLevel, label, level);

    public static string TableBy(string variable, int value) => string.Format(Strings.SheetSourceTableBy, variable, value);

    public static string Ability(string ability) => ability switch
    {
        Abilities.Str => Strings.SheetAbilityStr,
        Abilities.Dex => Strings.SheetAbilityDex,
        Abilities.Con => Strings.SheetAbilityCon,
        Abilities.Int => Strings.SheetAbilityInt,
        Abilities.Wis => Strings.SheetAbilityWis,
        Abilities.Cha => Strings.SheetAbilityCha,
        _ => ability,
    };

    public static string Class(string classIndex, string? name = null) => classIndex switch
    {
        "barbarian" => Strings.SheetClassBarbarian,
        "bard" => Strings.SheetClassBard,
        "cleric" => Strings.SheetClassCleric,
        "druid" => Strings.SheetClassDruid,
        "fighter" => Strings.SheetClassFighter,
        "monk" => Strings.SheetClassMonk,
        "paladin" => Strings.SheetClassPaladin,
        "ranger" => Strings.SheetClassRanger,
        "rogue" => Strings.SheetClassRogue,
        "sorcerer" => Strings.SheetClassSorcerer,
        "warlock" => Strings.SheetClassWarlock,
        "wizard" => Strings.SheetClassWizard,
        _ => string.IsNullOrWhiteSpace(name) ? classIndex : name,
    };

    public static string Override(string? note) =>
        string.IsNullOrWhiteSpace(note) ? ManualAdjustment : string.Format(Strings.SheetSourceManualAdjustmentNote, note.Trim());

    public static string Level(int level) => string.Format(Strings.SheetSourceLevel, level);

}

internal sealed class BreakdownBuilder
{
    private readonly List<BreakdownPart> _parts = [];

    public int Total { get; private set; }

    public BreakdownBuilder Add(string source, string label, int value, string? key = null)
    {
        _parts.Add(new BreakdownPart(source, label, value) { Key = key });
        Total += value;
        return this;
    }

    public BreakdownBuilder AddAll(IEnumerable<BreakdownPart> parts)
    {
        foreach (var part in parts)
        {
            _parts.Add(part);
            Total += part.Value;
        }

        return this;
    }

    public BreakdownBuilder SetTo(string source, string label, int value) => Add(source, label, value - Total);

    public BreakdownBuilder Clamp(int min, int max, string label)
    {
        var clamped = Math.Clamp(Total, min, max);
        return clamped == Total ? this : SetTo(BreakdownSources.Base, label, clamped);
    }

    public ValueBreakdown Build() => new(Total, _parts.ToArray());
}
