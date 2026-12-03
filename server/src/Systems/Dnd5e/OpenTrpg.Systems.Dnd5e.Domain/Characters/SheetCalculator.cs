using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    public const int DefaultSpeed = 30;

    public const int ShieldBonus = 2;

    public const int ImprovementMaxScore = 20;

    public const string BreathWeaponDcKey = "breathWeapon.dc";

    public const int DefaultCriticalRange = 20;

    public const int DefaultDeathSaveFailures = 3;

    public const string ClassSaveDcPrefix = "classSaveDc.";

    public const string PassiveInvestigationKey = "passiveInvestigation";
    public const string PassiveInsightKey = "passiveInsight";

    public static string SpeedKey(string mode) => $"{OverrideFields.Speed}.{mode}";

    public const string CantripSuffix = ".cantrip";

    private const string InvestigationSkill = "investigation";
    private const string InsightSkill = "insight";

    private const string Barbarian = "barbarian";
    private const string Monk = "monk";
    private const string Warlock = "warlock";
    private const string PerceptionSkill = "perception";
    private const string SkillProficiencyPrefix = "skill-";
    private const string SavingThrowProficiencyPrefix = "saving-throw-";

    public static CharacterSheet Calculate(SheetInput input)
    {
        ArgumentNullException.ThrowIfNull(input);
        return new Run(input).Build();
    }

    public static int? PreparedMax(string classIndex, int classLevel, int abilityModifier) => classIndex switch
    {
        "cleric" or "druid" or "wizard" => Math.Max(1, abilityModifier + classLevel),
        "paladin" => Math.Max(1, abilityModifier + classLevel / 2),
        _ => null,
    };

    public static int? PreparedMax(ClassInfo info, int classLevel, int abilityModifier) =>
        PreparedMax(info, classLevel, _ => abilityModifier);

    public static int? PreparedMax(ClassInfo info, int classLevel, Func<string, int> modifier)
    {
        ArgumentNullException.ThrowIfNull(info);
        ArgumentNullException.ThrowIfNull(modifier);
        if (info.PreparesSpells && info.Casting?.PreparedFormulaText is { } formula && PreparedFormula.Evaluate(formula, classLevel, modifier) is { } prepared)
        {
            return prepared;
        }

        var abilityModifier = info.SpellcastingAbility is { } ability ? modifier(ability) : 0;
        return PreparedMax(info.Index, classLevel, abilityModifier)
            ?? (info.PreparesSpells ? Math.Max(1, abilityModifier + classLevel / Math.Max(1, info.SpellcastingLevel)) : null);
    }

    public static int MaxSpellLevel(IReadOnlyList<int> slots)
    {
        ArgumentNullException.ThrowIfNull(slots);
        for (var level = slots.Count; level >= 1; level--)
        {
            if (slots[level - 1] > 0)
            {
                return level;
            }
        }

        return 0;
    }

    private static List<ResolvedClass> ResolveClasses(Dnd5eCharacter character, IReadOnlyList<ClassInfo> infos)
    {
        var byIndex = infos.GroupBy(i => i.Index, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);
        return character.OrderedClasses
            .Select(c => new ResolvedClass(
                c,
                byIndex.GetValueOrDefault(c.ClassIndex)
                    ?? throw new ArgumentException($"Missing catalog info for class '{c.ClassIndex}'.", nameof(infos))))
            .ToList();
    }

    private static bool IsPact(ClassInfo info) => info.IsPactCaster || info.Index == Warlock;

    private static bool HasProficiency(Dnd5eCharacter character, ProficiencyType type, string index, string datasetPrefix) =>
        FindProficiency(character, type, index, datasetPrefix) is not null;

    private static CharacterProficiency? FindProficiency(Dnd5eCharacter character, ProficiencyType type, string index, string datasetPrefix) =>
        character.Proficiencies
            .Where(p => p.Type == type && (p.Key == index || p.Key == datasetPrefix + index))
            .OrderByDescending(p => p.Expertise)
            .FirstOrDefault();

    private sealed record ResolvedClass(CharacterClassLevel Level, ClassInfo Info);
}
