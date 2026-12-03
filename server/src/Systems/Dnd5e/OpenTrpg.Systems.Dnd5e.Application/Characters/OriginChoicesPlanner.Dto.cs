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
    public static OriginChoicesDto ToDto(Dnd5eCharacter character, IReadOnlyList<PlannedOriginChoice> plan, ContentTexts texts) => new(
        character.Id,
        Missing(character, plan).Count == 0,
        plan.Select(c =>
            {
                var answer = Stored(character, c)?.Selection;
                if (c.Class is { } planned)
                {
                    var dto = planned.ToDto(texts);
                    return new OriginChoiceDto(
                        c.Key,
                        dto.Name,
                        c.Kind,
                        c.Source,
                        c.Choose,
                        c.Required,
                        null,
                        c.FreeText,
                        dto.Note,
                        dto.Options.Select(o => o.Requires is { } needs ? o with { Requires = needs with { ChoiceKey = ClassPrefix + needs.ChoiceKey } } : o).ToList(),
                        (answer?.Selected ?? []).Select(i => c.ItemDto(i, texts)).ToList(),
                        answer?.Feat is { } classFeat ? c.ItemDto(classFeat, texts) : null,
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
                    c.NameLocalized is null ? c.Name : texts.For(c.TextSource, c.NameLocalized).Text("name", c.Name),
                    c.Kind,
                    c.Source,
                    c.Choose,
                    c.Required,
                    c.Amount,
                    c.FreeText,
                    c.Note,
                    c.Options.Select(o => (o, t: o.TextsIn(texts)))
                        .Select(x => (x.o, x.t, Name: x.t.Named("name", x.o.Name)))
                        .Select(x => new LevelUpOptionDto(
                            x.o.Index,
                            x.Name.Name,
                            x.o.DescriptionIn(x.t),
                            x.o.PrerequisitesText,
                            x.o.Eligible,
                            x.o.Reason,
                            x.o.SpellLevel,
                            x.o.Preview,
                            x.o.Definition?.AbilityIncrease is { } increase ? new AbilityIncreaseDto(increase.Amount, increase.From) : null,
                            x.o.SpellCategory)
                    {
                        OriginalName = x.Name.OriginalName,
                        DamageType = x.o.DamageType,
                        ItemId = x.o.ItemId,
                        RemoveSavingThrows = x.o.Definition?.Grants.RemoveSavingThrows is { } remove
                                ? new RemoveSavingThrowsDto(remove.Choose, remove.From)
                                : null,
                        SkillChoicesDelta = x.o.Definition?.Grants.SkillChoicesDelta ?? 0,
                    })
                        .ToList(),
                    (answer?.Selected ?? []).Select(i => c.ItemDto(i, texts)).ToList(),
                    answer?.Feat is { } feat ? c.ItemDto(feat, texts) : null,
                    answer?.Ability)
                {
                    RemovedSavingThrows = answer?.RemovedSavingThrows ?? [],
                    Fixed = c.Fixed.Select(f => new ChoiceItemDto(f.Index, c.FixedName(f, texts))).ToList(),
                    Label = c.Label is { } label ? texts.For(c.TextSource, c.LabelLocalized).Text("label", label) : null,
                };
            })
            .ToList());

    private static List<PlannedOption> FeatOptions(Dnd5eCharacter character, string key, IReadOnlyList<OptionDefinition> feats, CharacterSheet? sheet, string? size, Func<string, string?> prerequisiteName)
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
                    Name = i => prerequisiteName(i) ?? i,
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
