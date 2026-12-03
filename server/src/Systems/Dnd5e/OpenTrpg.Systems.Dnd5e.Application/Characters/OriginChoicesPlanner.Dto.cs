using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesPlanner
{
    public static OriginChoicesDto ToDto(Dnd5eCharacter character, IReadOnlyList<PlannedOriginChoice> plan) => new(
        character.Id,
        Missing(character, plan).Count == 0,
        plan.Select(c =>
            {
                var answer = Stored(character, c)?.Selection;
                if (c.Class is { } planned)
                {
                    var dto = planned.ToDto();
                    return new OriginChoiceDto(
                        c.Key,
                        c.Name,
                        c.Kind,
                        c.Source,
                        c.Choose,
                        c.Required,
                        null,
                        c.FreeText,
                        c.Note,
                        dto.Options.Select(o => o.Requires is { } needs ? o with { Requires = needs with { ChoiceKey = ClassPrefix + needs.ChoiceKey } } : o).ToList(),
                        (answer?.Selected ?? []).Select(ChoiceItemDto.From).ToList(),
                        answer?.Feat is { } classFeat ? ChoiceItemDto.From(classFeat) : null,
                        answer?.Ability)
                    {
                        RemovedSavingThrows = answer?.RemovedSavingThrows ?? [],
                        ClassIndex = c.ClassIndex,
                        Level = ClassLevel,
                        SetId = planned.Rule.SetId,
                        Requires = c.Requires,
                        Warning = planned.Warning,
                        Fixed = dto.Fixed,
                        Label = dto.Label,
                        LinkedTo = dto.LinkedTo is { } link ? link with { ChoiceKey = ClassPrefix + link.ChoiceKey } : null,
                    };
                }

                return new OriginChoiceDto(
                    c.Key,
                    c.Name,
                    c.Kind,
                    c.Source,
                    c.Choose,
                    c.Required,
                    c.Amount,
                    c.FreeText,
                    c.Note,
                    c.Options.Select(o => new LevelUpOptionDto(
                            o.Index,
                            o.Name,
                            o.Description,
                            o.PrerequisitesText,
                            o.Eligible,
                            o.Reason,
                            o.SpellLevel,
                            o.Preview,
                            o.Definition?.AbilityIncrease is { } increase ? new AbilityIncreaseDto(increase.Amount, increase.From) : null,
                            o.SpellCategory)
                    {
                        DamageType = o.DamageType,
                        ItemId = o.ItemId,
                        RemoveSavingThrows = o.Definition?.Grants.RemoveSavingThrows is { } remove
                                ? new RemoveSavingThrowsDto(remove.Choose, remove.From)
                                : null,
                        SkillChoicesDelta = o.Definition?.Grants.SkillChoicesDelta ?? 0,
                    })
                        .ToList(),
                    (answer?.Selected ?? []).Select(ChoiceItemDto.From).ToList(),
                    answer?.Feat is { } feat ? ChoiceItemDto.From(feat) : null,
                    answer?.Ability)
                {
                    RemovedSavingThrows = answer?.RemovedSavingThrows ?? [],
                    Fixed = c.Fixed.Select(ChoiceItemDto.From).ToList(),
                    Label = c.Label,
                };
            })
            .ToList());

    private static List<PlannedOption> FeatOptions(Dnd5eCharacter character, string key, IReadOnlyList<OptionDefinition> feats, CharacterSheet? sheet, string? size)
    {
        var taken = character.OriginChoices
            .Where(c => c.Key != key && c.Selection.Feat is not null)
            .Select(c => c.Selection.Feat!.Index)
            .ToHashSet(StringComparer.Ordinal);
        return feats
            .OrderBy(f => f.Name, StringComparer.Ordinal)
            .Select(f =>
            {
                var originPrerequisites = new OptionPrerequisites(null, null, null, f.Prerequisites.Abilities) { Races = f.Prerequisites.Races, Sizes = f.Prerequisites.Sizes };
                var reason = taken.Contains(f.Index) ? Strings.CharOriginFeatAlreadyHave : sheet is null ? null : PrerequisiteEvaluator.WhyNot(originPrerequisites, new PrerequisiteFacts
                {
                    Character = character,
                    Sheet = sheet,
                    CharacterLevel = character.TotalLevel,
                    ClassLevel = character.TotalLevel,
                    Size = size,
                });
                return new PlannedOption(f.Index, f.Name, f.Description, f.PrerequisitesText, reason is null, reason, null, f, []);
            })
            .ToList();
    }

    private static int Answered(CharacterChoice? choice) =>
        choice?.Selection is not { } selection ? 0
        : selection.Feat is not null ? 1
        : selection.Selected.Count > 0 ? selection.Selected.Count
        : selection.Asi is { Count: > 0 } ? 1
        : 0;
}
