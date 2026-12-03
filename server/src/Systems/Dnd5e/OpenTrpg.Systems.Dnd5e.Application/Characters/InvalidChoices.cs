using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record InvalidChoiceDto(string ReplaceKey, string? ClassIndex, string Key, int Level, string Kind, string SetId, ChoiceItemDto Item, string Reason, string Code);

public sealed record InvalidChoicesDto(Guid CharacterId, IReadOnlyList<InvalidChoiceDto> Invalid, IReadOnlyList<LevelUpChoiceDto> Choices);

public sealed record ReplaceInvalidChoicesRequest(IReadOnlyList<LevelUpChoiceAnswer>? Choices);

public sealed class ReplaceInvalidChoicesRequestValidator : AbstractValidator<ReplaceInvalidChoicesRequest>
{
    public ReplaceInvalidChoicesRequestValidator()
    {
        RuleFor(x => x.Choices!.Count).LessThanOrEqualTo(LevelUpRequestValidator.MaxChoices)
            .WithMessage(_ => string.Format(Strings.CharChoicesTooMany, LevelUpRequestValidator.MaxChoices))
            .When(x => x.Choices is not null)
            .OverridePropertyName("choices");
        RuleForEach(x => x.Choices).Must(c => c is not null && !string.IsNullOrWhiteSpace(c.Key))
            .WithMessage(_ => Strings.CharChoiceKeyRequired)
            .When(x => x.Choices is not null);
    }
}

public sealed record PlannedReplacement(InvalidChoice Invalid, PlannedChoice Choice);

public sealed partial class InvalidChoicesPlanner(ICatalogRepository catalog, CatalogScopeContext scope, IContentTextSource texts)
{
    public const string KeyPrefix = "replace.";

    public static bool IsReplacement(string key) => key.StartsWith(KeyPrefix, StringComparison.Ordinal);

    public static InvalidChoiceDto ToDto(InvalidChoice invalid) => new(
        KeyPrefix + invalid.Item.Index, invalid.ClassIndex, invalid.Key, invalid.Level, invalid.Kind, invalid.SetId, ChoiceItemDto.From(invalid.Item), invalid.Reason, invalid.Code);

    public async Task<IReadOnlyList<InvalidChoice>> FindAsync(Dnd5eCharacter character, CharacterSheet sheet, CancellationToken cancellationToken = default)
    {
        var indexes = ChoiceEffects.OptionIndexes(character).Distinct(StringComparer.Ordinal).ToList();
        if (indexes.Count == 0)
        {
            return [];
        }

        var options = (await catalog.ListOptionsByIndexAsync(indexes, cancellationToken)).ToDictionary(o => o.Index, StringComparer.Ordinal);
        var required = options.Values.SelectMany(o => o.Prerequisites.ReferencedOptions).Where(i => !options.ContainsKey(i)).Distinct(StringComparer.Ordinal).ToList();
        var named = required.Count == 0 ? options : options.Values.Concat(await catalog.ListOptionsByIndexAsync(required, cancellationToken)).ToDictionary(o => o.Index, StringComparer.Ordinal);
        var resolved = await texts.GetAsync(cancellationToken);
        return ChoiceValidity.Find(character, sheet, options.GetValueOrDefault, scope.Current is null ? null : scope.Allows, i => OptionName(named, resolved, i));
    }

    private static string? OptionName(Dictionary<string, OptionDefinition> options, ContentTexts texts, string index) =>
        options.GetValueOrDefault(index) is { } o ? texts.Name(o.Source, o.LocalizedJson, o.Name) : null;

    public async Task<IReadOnlyList<PlannedReplacement>> PlanAsync(Dnd5eCharacter character, CharacterSheet sheet, CancellationToken cancellationToken = default)
    {
        var invalid = await FindAsync(character, sheet, cancellationToken);
        if (invalid.Count == 0)
        {
            return [];
        }

        var setIds = invalid.Select(i => i.SetId).Append(OptionSets.PactBoons).ToHashSet(StringComparer.Ordinal);
        var all = await catalog.ListOptionsBySetAsync(setIds, cancellationToken);
        var byIndex = all.GroupBy(o => o.Index, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First(), StringComparer.Ordinal);
        var invalidIndexes = invalid.Select(i => i.Item.Index).ToHashSet(StringComparer.Ordinal);
        var picks = character.ActivePicks().Select(p => p.Item.Index).Where(i => !invalidIndexes.Contains(i)).ToHashSet(StringComparer.Ordinal);
        var resolved = await texts.GetAsync(cancellationToken);

        return invalid.Select(i =>
            {
                var options = all
                    .Where(o => o.SetId == i.SetId && !picks.Contains(o.Index) && !invalidIndexes.Contains(o.Index))
                    .Where(o => i.Code != InvalidChoiceCodes.LinkedChoiceChanged || o.Parent == i.LinkedParent)
                    .OrderBy(o => o.Name, StringComparer.Ordinal)
                    .Select(o =>
                    {
                        var reason = ChoiceValidity.WhyNot(o, character, sheet, i.ClassIndex, picks, byIndex.GetValueOrDefault, optionName: index => OptionName(byIndex, resolved, index));
                        return new PlannedOption(o.Index, o.Name, o.Description, o.PrerequisitesText, reason is null, reason, null, o, []);
                    })
                    .ToList();
                var rule = new LevelChoiceRule
                {
                    Id = $"replace/{i.ClassIndex ?? "-"}/{i.Key}/{i.Item.Index}",
                    ClassIndex = i.ClassIndex ?? string.Empty,
                    Level = i.Level,
                    Key = KeyPrefix + i.Item.Index,
                    Name = string.Format(Strings.CharInvalidReplaceName, i.Item.Name),
                    Kind = i.IsFeat ? LevelChoiceKind.AsiOrFeat : LevelChoiceKind.OptionSet,
                    SetId = i.SetId,
                    Choose = 1,
                    Note = i.Code != InvalidChoiceCodes.Prerequisites
                        ? string.Format(Strings.CharInvalidReplaceNotePack, i.Reason)
                        : string.Format(Strings.CharInvalidReplaceNoteRequirements, i.Reason),
                };
                return new PlannedReplacement(i, new PlannedChoice(rule, options.Any(o => o.Eligible) ? 1 : 0, false, options, [i.Item]));
            })
            .ToList();
    }
}
