using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial record ChoiceEffects(
    IReadOnlyList<FeatureModifier> Modifiers,
    IReadOnlyList<AbilityIncreaseEffect> AbilityIncreases,
    IReadOnlyList<ChoiceResourceEffect> Resources)
{
    public static string AbilityScoreImprovement => Strings.SheetAbilityScoreImprovement;

    public IReadOnlyList<AbilityIncreaseEffect> OriginAbilityBonuses { get; init; } = [];

    public IReadOnlyList<GrantEffect> Grants { get; init; } = [];

    public IReadOnlyList<ChosenResistance> ChosenResistances { get; init; } = [];

    public IReadOnlyList<GrantedSpellcasting> GrantedSpellcasting { get; init; } = [];

    public IReadOnlyList<TriggerEffect> Triggers { get; init; } = [];

    public IReadOnlyList<CounterEffect> Counters { get; init; } = [];

    public IReadOnlyList<CounterSourceEffect> CounterSources { get; init; } = [];

    public IReadOnlyList<CounterActionEffect> CounterActions { get; init; } = [];

    public IReadOnlyList<string> AtWillSpells { get; init; } = [];

    public static string SpellKey(string spellClassIndex, string spellIndex) => $"{spellClassIndex}.{spellIndex}";

    public static IEnumerable<string> AtWillKeys(OptionGrants grants, string spellClassIndex)
    {
        ArgumentNullException.ThrowIfNull(grants);
        return grants.Spells.Where(s => s.AtWill).Select(s => SpellKey(spellClassIndex, s.Index));
    }

    public static string SpellClassIndex(OptionGrants grants, string sourceIndex, string classIndex)
    {
        ArgumentNullException.ThrowIfNull(grants);
        return grants.SpellcastingAbility is not null ? sourceIndex : classIndex;
    }

    public static IEnumerable<ChoiceResourceEffect> SpellUseResources(OptionGrants grants, string spellClassIndex, string? classIndex, string label, Func<string, string?> spellName)
    {
        ArgumentNullException.ThrowIfNull(grants);
        ArgumentNullException.ThrowIfNull(spellName);
        foreach (var spell in grants.Spells)
        {
            if (spell.Uses is not { } uses)
            {
                continue;
            }

            var key = $"{spellClassIndex}.{spell.Index}";
            var name = spellName(spell.Index) ?? spell.Index;
            yield return new ChoiceResourceEffect(
                classIndex,
                new OptionResource(
                    key.Length > Dnd5eCharacter.IndexMaxLength ? key[..Dnd5eCharacter.IndexMaxLength] : key,
                    name.Length > CharacterResource.NameMaxLength ? name[..CharacterResource.NameMaxLength] : name,
                    "1",
                    uses.Recharge)
                {
                    MaxByLevel = new ScaledTable<int>(new Dictionary<int, int> { [Math.Max(1, spell.MinLevel ?? 1)] = Math.Min(uses.Max, CharacterResource.MaxUses) }),
                    RechargeText = uses.RechargeText,
                    Regain = uses.Regain,
                })
            {
                Label = label,
                SourceKind = ResourceSourceKinds.Spell,
                SourceIndex = spell.Index,
            };
        }
    }

    public static string OriginLabel(string name, string key) =>
        $"{name} ({(key == OriginChoiceKeys.StarterFeat ? Strings.SheetOriginStarterFeat : OriginChoiceKeys.IsBackground(key) ? Strings.SheetLabelBackground : OriginChoiceKeys.IsSubrace(key) ? Strings.SheetLabelSubrace : Strings.SheetLabelRace)})";

    public static string OriginSource(string key) =>
        key == OriginChoiceKeys.StarterFeat ? BreakdownSources.Feature
        : OriginChoiceKeys.IsBackground(key) ? BreakdownSources.Background : OriginChoiceKeys.IsSubrace(key) ? BreakdownSources.Subrace : BreakdownSources.Race;

    public static ChoiceEffects None { get; } = new([], [], []);

    public static string? Describe(IReadOnlyList<string> paragraphs)
    {
        ArgumentNullException.ThrowIfNull(paragraphs);
        var text = string.Join("\n\n", paragraphs.Where(p => !string.IsNullOrWhiteSpace(p))).Trim();
        return text.Length == 0 ? null : text;
    }

    public static string PartKey(string optionIndex, string? classIndex, string key, int level) =>
        classIndex is null ? $"{optionIndex}/{key}" : $"{optionIndex}/{level}";

    public static string Label(string name, int level) => string.Format(Strings.SheetLabelWithLevel, name, level);
}
