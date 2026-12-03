using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial record ChoiceEffects
{
    public static ChoiceEffects Build(
        Dnd5eCharacter character,
        Func<string, OptionDefinition?> findOption,
        Func<string, string?>? spellName = null,
        Func<OptionDefinition, string>? optionName = null,
        Func<CharacterChoice, string>? choiceName = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(findOption);
        spellName ??= _ => null;
        var nameOf = optionName ?? (o => o.Name);
        string NameOf(CharacterChoice choice) => choiceName?.Invoke(choice) ?? choice.Selection.Name;
        var spellcasting = new List<GrantedSpellcasting>();

        var modifiers = new List<FeatureModifier>();
        var increases = new List<AbilityIncreaseEffect>();
        var resources = new List<ChoiceResourceEffect>();

        var originBonuses = new List<AbilityIncreaseEffect>();
        var choices = character.Choices.Where(c => c.Key != CharacterChoice.HitPointsKey).ToList();

        var grants = new List<GrantEffect>();
        var triggers = new List<TriggerEffect>();
        var counters = new List<CounterEffect>();
        var counterSources = new List<CounterSourceEffect>();
        var counterActions = new List<CounterActionEffect>();
        var atWill = new List<string>();
        void AddOption(OptionDefinition option, string? classIndex, string label, string partKey, string? chosenAbility, string source, string kind, IReadOnlyList<string>? removedSaves = null)
        {
            modifiers.AddRange(option.Modifiers.Select(m => FeatureModifier.From(label, m, classIndex, option.Index) with { PartKey = partKey }));
            triggers.AddRange(option.Triggers.Select(t => new TriggerEffect(label, classIndex, t)));
            counters.AddRange(option.Counters.Counters.Select(c => new CounterEffect(label, classIndex, c)));
            counterSources.AddRange(option.Counters.Sources.Select(s => new CounterSourceEffect(label, s)));
            counterActions.AddRange(option.Counters.Actions.Select(a => new CounterActionEffect(label, classIndex, a)));
            if (option.Grants is { HasSheetEffects: true } sheetGrants)
            {
                grants.Add(new GrantEffect(label, source, sheetGrants) { RemovedSavingThrows = removedSaves ?? [] });
            }

            if (option.AbilityIncrease is { } increase
                && (chosenAbility ?? (increase.From.Count == 1 ? increase.From[0] : null)) is { } ability
                && Abilities.IsValid(ability))
            {
                increases.Add(new AbilityIncreaseEffect(label, ability, increase.Amount, source) { Key = partKey });
            }

            if (option.Resource is { } resource)
            {
                resources.Add(new ChoiceResourceEffect(classIndex, resource)
                {
                    Label = label,
                    SourceKind = kind,
                    SourceIndex = option.Index,
                    SourceDescription = Describe(option.Description),
                });
            }

            var spellClass = SpellClassIndex(option.Grants, option.Index, classIndex ?? CharacterSpell.OriginClassIndex);
            if (option.Grants is { SpellcastingAbility: { } castingAbility, HasSpells: true } && spellcasting.All(g => g.Key != option.Index))
            {
                spellcasting.Add(new GrantedSpellcasting(option.Index, nameOf(option), castingAbility));
            }

            resources.AddRange(SpellUseResources(option.Grants, spellClass, classIndex, label, spellName));
            atWill.AddRange(AtWillKeys(option.Grants, spellClass));
        }

        bool ReplacedLater(CharacterChoice choice, string index) =>
            choices.Any(c => c != choice && c.ClassIndex == choice.ClassIndex && c.Key == choice.Key
                && (c.Level > choice.Level || (c.Level == choice.Level && c.CreatedAt > choice.CreatedAt))
                && c.Selection.Replaced.Any(r => r.Index == index));

        foreach (var choice in choices.OrderBy(c => c.CreatedAt))
        {
            var selection = choice.Selection;
            foreach (var (ability, amount) in selection.Asi ?? new Dictionary<string, int>())
            {
                if (!Abilities.IsValid(ability) || amount <= 0)
                {
                    continue;
                }

                if (choice.IsOrigin)
                {
                    var source = OriginSource(choice.Key);
                    var origin = source == BreakdownSources.Subrace ? BreakdownLabels.Subrace : source == BreakdownSources.Background ? BreakdownLabels.Background : BreakdownLabels.Race;
                    originBonuses.Add(new AbilityIncreaseEffect($"{origin} ({BreakdownLabels.Chosen})", ability, amount, source));
                }
                else
                {
                    increases.Add(new AbilityIncreaseEffect(Label(AbilityScoreImprovement, choice.Level), ability, amount));
                }
            }

            if (selection.Feat is { } feat && !ReplacedLater(choice, feat.Index) && findOption(feat.Index) is { } featOption)
            {
                var label = choice.IsOrigin ? OriginLabel(nameOf(featOption), choice.Key) : Label(nameOf(featOption), choice.Level);
                AddOption(featOption, choice.ClassIndex, label, PartKey(feat.Index, choice.ClassIndex, choice.Key, choice.Level), selection.Ability, choice.IsOrigin ? OriginSource(choice.Key) : BreakdownSources.Feature, ResourceSourceKinds.Feat, selection.RemovedSavingThrows);
            }
        }

        foreach (var pick in character.ActivePicks().Where(p => p.SetId is not null && p.Kind is not (nameof(LevelChoiceKind.AsiOrFeat) or OriginChoiceKeys.FeatKind)))
        {
            if (findOption(pick.Item.Index) is { } option)
            {
                AddOption(option, pick.ClassIndex, Label(nameOf(option), pick.Level), PartKey(option.Index, pick.ClassIndex, pick.Key, pick.Level), null, BreakdownSources.Feature, ResourceSourceKinds.Option);
            }
        }

        string ResistanceLabel(ActivePick pick)
        {
            var slash = pick.Key.IndexOf('/', StringComparison.Ordinal);
            if (slash > 0 && findOption(pick.Key[..slash]) is { } owner)
            {
                return Label(nameOf(owner), pick.Level);
            }

            return choices.FirstOrDefault(c => c.ClassIndex == pick.ClassIndex && c.Key == pick.Key) is { } choice
                ? (choice.IsOrigin ? OriginLabel(NameOf(choice), choice.Key) : Label(NameOf(choice), pick.Level))
                : pick.Key;
        }

        var resistances = character.ActivePicks()
            .Where(p => p.Kind == nameof(LevelChoiceKind.Resistance))
            .Select(p => new ChosenResistance(ResistanceLabel(p), p.Item.Index))
            .ToList();

        return new ChoiceEffects(modifiers, increases, resources)
        {
            OriginAbilityBonuses = originBonuses,
            Grants = grants,
            ChosenResistances = resistances,
            GrantedSpellcasting = spellcasting,
            Triggers = triggers,
            Counters = counters,
            CounterSources = counterSources,
            CounterActions = counterActions,
            AtWillSpells = atWill,
        };
    }
}
