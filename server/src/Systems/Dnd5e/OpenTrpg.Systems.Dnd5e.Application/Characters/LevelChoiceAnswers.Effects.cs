using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static partial class LevelChoiceAnswers
{
    public static void ApplyEffects(Dnd5eCharacter character, string classIndex, PlannedChoice choice, ChoiceSelection selection, List<string> replacedOptions, DateTimeOffset now)
    {
        if (ProficiencyTypeOf(choice.Rule.Kind) is { } replacedType)
        {
            foreach (var item in selection.Replaced)
            {
                character.RemoveReplacedProficiency(replacedType, item.Index, ProficiencySource.Class);
            }
        }

        switch (choice.Rule.Kind)
        {
            case LevelChoiceKind.Subclass when selection.Selected.Count == 1:
                character.SetSubclass(classIndex, selection.Selected[0].Index, now);
                break;
            case LevelChoiceKind.Expertise:
                foreach (var item in selection.Selected)
                {
                    character.GrantExpertise(item.Index == "thieves-tools" ? ProficiencyType.Tool : ProficiencyType.Skill, item.Index);
                }

                break;
            case LevelChoiceKind.Skill:
                foreach (var item in selection.Selected)
                {
                    character.AddProficiency(ProficiencyType.Skill, item.Index, ProficiencySource.Class);
                }

                break;
            case LevelChoiceKind.SavingThrow:
                foreach (var item in selection.Selected)
                {
                    character.AddProficiency(ProficiencyType.SavingThrow, item.Index, ProficiencySource.Class);
                }

                break;
            case LevelChoiceKind.Weapon:
                foreach (var item in selection.Selected)
                {
                    character.AddProficiency(ProficiencyType.Weapon, item.Index, ProficiencySource.Class);
                }

                break;
            case LevelChoiceKind.Resistance:
                break;
            case LevelChoiceKind.Language or LevelChoiceKind.Tool:
                var type = choice.Rule.Kind == LevelChoiceKind.Language ? ProficiencyType.Language : ProficiencyType.Tool;
                foreach (var item in selection.Selected)
                {
                    character.AddProficiency(type, item.Index, ProficiencySource.Class);
                }

                break;
            case LevelChoiceKind.CantripsKnown or LevelChoiceKind.SpellsKnown or LevelChoiceKind.SpellbookSpells:
                foreach (var item in selection.Replaced)
                {
                    character.RemoveSpell(item.Index, classIndex);
                }

                var prepared = choice.Rule.Kind != LevelChoiceKind.SpellbookSpells;
                foreach (var item in selection.Selected)
                {
                    character.AddSpell(item.Index, classIndex, prepared, alwaysPrepared: false);
                }

                break;
            case LevelChoiceKind.OptionSet or LevelChoiceKind.Custom:
                replacedOptions.AddRange(selection.Replaced.Select(r => r.Index));
                break;
        }
    }

    private static ProficiencyType? ProficiencyTypeOf(LevelChoiceKind kind) => kind switch
    {
        LevelChoiceKind.Skill => ProficiencyType.Skill,
        LevelChoiceKind.SavingThrow => ProficiencyType.SavingThrow,
        LevelChoiceKind.Weapon => ProficiencyType.Weapon,
        LevelChoiceKind.Language => ProficiencyType.Language,
        LevelChoiceKind.Tool => ProficiencyType.Tool,
        _ => null,
    };

    public static HashSet<string> PendingPicks(IReadOnlyDictionary<string, Answer> answers) =>
        answers.Values.SelectMany(a => a.Feat is null ? a.Selected : [.. a.Selected, a.Feat]).ToHashSet(StringComparer.Ordinal);

    public static Dictionary<string, IReadOnlyList<string>> PendingChoices(IReadOnlyDictionary<string, Answer> answers) =>
        answers.Values.ToDictionary(
            a => a.Key,
            a => (IReadOnlyList<string>)(a.Feat is null ? a.Selected : [.. a.Selected, a.Feat]),
            StringComparer.Ordinal);

    public static ChoiceSelection? Resolve(CharacterSheet sheet, PlannedChoice choice, Answer answer) =>
        choice.Rule.Kind == LevelChoiceKind.AsiOrFeat ? ResolveImprovement(sheet, choice, answer) : ResolvePicks(choice, answer);

    public static async Task ApplyAllEffectsAsync(
        ICatalogRepository catalog,
        Dnd5eCharacter character,
        string classIndex,
        IReadOnlyList<(PlannedChoice Choice, ChoiceSelection Selection)> resolved,
        List<string> replacedOptions,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        foreach (var (choice, selection) in resolved.Where(r => r.Choice.Rule.Kind != LevelChoiceKind.Expertise))
        {
            ApplyEffects(character, classIndex, choice, selection, replacedOptions, now);
        }

        await ChoiceGrants.ApplyAsync(catalog, character, replacedOptions, now, cancellationToken);
        foreach (var (choice, selection) in resolved.Where(r => r.Choice.Rule.Kind == LevelChoiceKind.Expertise))
        {
            ApplyEffects(character, classIndex, choice, selection, replacedOptions, now);
        }
    }
}
