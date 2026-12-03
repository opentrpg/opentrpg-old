using System.Text.Json;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record RestReplacementsDto(IReadOnlyList<LevelUpChoiceDto> Choices);

public sealed record PendingRestReplacementDto(string Key, string Name, IReadOnlyList<ChoiceItemDto> Selected, IReadOnlyList<ChoiceItemDto> Replaced)
{
    public static PendingRestReplacementDto From(RestReplacement replacement) => new(
        replacement.Key,
        replacement.Name,
        replacement.Selected.Select(ChoiceItemDto.From).ToList(),
        replacement.Replaced.Select(ChoiceItemDto.From).ToList());
}

public sealed class RestReplacements(LevelUpPlanner planner, ICatalogRepository catalog)
{
    public const string Field = "replacements";

    public async Task<IReadOnlyList<(PlannedChoice Choice, ChoiceSelection Selection)>> ResolveAsync(
        Dnd5eCharacter character,
        RestKind kind,
        IReadOnlyList<LevelUpChoiceAnswer> answers,
        CancellationToken cancellationToken = default)
    {
        if (answers.Count == 0)
        {
            return [];
        }

        if (answers.Count > LevelUpRequestValidator.MaxChoices)
        {
            throw AppException.Validation(Field, string.Format(Strings.CharChoicesTooMany, LevelUpRequestValidator.MaxChoices));
        }

        var parsed = LevelChoiceAnswers.Parse(answers);
        var choices = await planner.BuildRestReplacementsAsync(character, kind, cancellationToken);
        var result = new List<(PlannedChoice, ChoiceSelection)>();
        foreach (var answer in parsed.Values)
        {
            var choice = choices.FirstOrDefault(c => c.Rule.Key == answer.Key)
                ?? throw AppException.Validation(Field, string.Format(Strings.CharLevelUpChoiceUnknown, answer.Key));
            if (LevelChoiceAnswers.ResolvePicks(choice, answer) is { } selection)
            {
                LinkedChoices.Check(choice, selection, LinkedChoices.Stored(character, choice.Rule.ClassIndex));
                result.Add((choice, selection));
            }
        }

        return result;
    }

    public static IReadOnlyList<RestReplacement> ToPayload(IReadOnlyList<(PlannedChoice Choice, ChoiceSelection Selection)> resolved) =>
        resolved.Select(r => new RestReplacement(r.Choice.Rule.Key, r.Choice.Rule.Name, r.Selection.Selected, r.Selection.Replaced)).ToList();

    public static IReadOnlyList<LevelUpChoiceAnswer> ToAnswers(IReadOnlyList<RestReplacement> replacements) =>
        replacements.Select(r => new LevelUpChoiceAnswer(
                r.Key,
                JsonSerializer.SerializeToElement(r.Selected.Select(s => s.Index).ToList()),
                r.Replaced.Select(s => s.Index).ToList()))
            .ToList();

    public async Task ApplyAsync(Dnd5eCharacter character, RestKind kind, IReadOnlyList<RestReplacement> replacements, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var resolved = await ResolveAsync(character, kind, ToAnswers(replacements), cancellationToken);
        foreach (var group in resolved.GroupBy(r => r.Choice.Rule.ClassIndex, StringComparer.Ordinal))
        {
            foreach (var (choice, selection) in group)
            {
                character.RecordChoice(choice.Rule.Level, choice.Rule.ClassIndex, choice.Rule.Key, selection, now);
            }

            await LevelChoiceAnswers.ApplyAllEffectsAsync(catalog, character, group.Key, group.ToList(), [], now, cancellationToken);
        }
    }

    public static List<LevelUpChoiceAnswer>? Read(JsonElement payload)
    {
        if (payload.ValueKind != JsonValueKind.Object || !payload.TryGetProperty(Field, out var value) || value.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        try
        {
            return value.Deserialize<List<LevelUpChoiceAnswer>>(new JsonSerializerOptions(JsonSerializerDefaults.Web));
        }
        catch (JsonException)
        {
            throw AppException.Validation(Field, Strings.Dnd5eRestReplacementsFormat);
        }
    }
}
