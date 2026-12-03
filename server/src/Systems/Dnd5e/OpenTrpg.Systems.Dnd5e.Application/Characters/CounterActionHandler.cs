using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class CounterActionHandler(CharacterTracker tracker, ICharacterSheetService sheets, CounterEvents events, IDateTimeProvider clock)
{
    public async Task<CounterActionResultDto> RunAsync(Guid currentUserId, Guid characterId, string key, CounterActionRequest? request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await sheets.RecalculateAsync(character, cancellationToken);
        await tracker.LabelResourcesAsync(character, sheet, cancellationToken);
        var action = sheet.CounterActions.FirstOrDefault(a => a.Key == key)
            ?? throw AppException.NotFound(string.Format(Strings.CharCounterActionNotFound, key));
        var counter = sheet.Counters.First(c => c.Key == action.Counter);
        var value = CounterActionRolls.Evaluate(action, character, sheet)
            ?? throw AppException.NotFound(string.Format(Strings.CharCounterActionNotFound, key));
        var amount = value.IsFixed
            ? value.Min
            : request?.Value is { } rolled && rolled >= value.Min && rolled <= value.Max
                ? rolled
                : throw AppException.Validation("value", string.Format(Strings.CharPanelValueRequired, value.Min, value.Max));
        if (action.ResourceKey is { } resourceKey)
        {
            var resource = character.Resources.FirstOrDefault(r => r.IsAuto && r.Key == resourceKey)
                ?? throw AppException.Validation("key", string.Format(Strings.CharCounterActionNoUses, (await tracker.TextsAsync(cancellationToken)).Name(action.Rule?.TextSource, action.Rule?.Localized, action.Name).Name));
            character.SpendResource(resource.Id, 1, clock.UtcNow);
        }

        var total = character.AddToCounter(counter, amount, await events.RoundAsync(character, cancellationToken), clock.UtcNow);
        var detail = await tracker.SaveAsync(character, cancellationToken);
        return new CounterActionResultDto(action.Key, counter.Key, amount, total, value.Text, detail);
    }
}
