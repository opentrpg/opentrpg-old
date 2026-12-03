namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class OriginChoiceKeys
{
    public const string RacePrefix = "race.";
    public const string SubracePrefix = "race.subrace.";
    public const string BackgroundPrefix = "background.";

    public const string StarterFeat = "campaign.starterFeat";

    public const string AbilityBonuses = "abilityBonuses";
    public const string Skills = "skills";
    public const string Languages = "languages";
    public const string Tools = "tools";
    public const string Cantrip = "cantrip";
    public const string Feat = "feat";
    public const string TraitPrefix = "trait.";

    public const string AbilityBonusKind = "AbilityBonus";
    public const string SkillKind = "Skill";
    public const string LanguageKind = "Language";
    public const string ToolKind = "Tool";
    public const string CantripKind = "Cantrip";
    public const string FeatKind = "Feat";
    public const string TraitOptionKind = "TraitOption";

    public const string RaceGrantPrefix = "race.grant.";
    public const string SubraceGrantPrefix = "race.subrace.grant.";
    public const string BackgroundGrantPrefix = "background.grant.";
    public const string InsteadSuffix = ".instead";

    public const string ArmorKind = "Armor";
    public const string WeaponKind = "Weapon";
    public const string SavingThrowKind = "SavingThrow";
    public const string SpellKind = "Spell";

    public static bool IsGrant(string key) =>
        key.StartsWith(RaceGrantPrefix, StringComparison.Ordinal)
        || key.StartsWith(SubraceGrantPrefix, StringComparison.Ordinal)
        || key.StartsWith(BackgroundGrantPrefix, StringComparison.Ordinal);

    public static string GrantPrefix(string prefix) => prefix + "grant.";

    public static string Group(string prefix, string kind, string groupKey) => $"{prefix}{kind}.{groupKey}";

    public static string GroupGrant(string prefix, string kind, string groupKey) => $"{GrantPrefix(prefix)}{kind}.{groupKey}";

    public static bool IsOrigin(string key) =>
        key.StartsWith(RacePrefix, StringComparison.Ordinal) || key.StartsWith(BackgroundPrefix, StringComparison.Ordinal) || key == StarterFeat;

    public static bool IsBackground(string key) => key.StartsWith(BackgroundPrefix, StringComparison.Ordinal);

    public static bool IsSubrace(string key) => key.StartsWith(SubracePrefix, StringComparison.Ordinal);
}
