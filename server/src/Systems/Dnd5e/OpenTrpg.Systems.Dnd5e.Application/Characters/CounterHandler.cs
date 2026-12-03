using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class CounterHandler(CharacterTracker tracker, CounterEvents events, IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> SetAsync(Guid currentUserId, Guid characterId, string key, CounterValueRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var counter = sheet.Counters.FirstOrDefault(c => c.Key == key)
            ?? throw AppException.NotFound(string.Format(Strings.CharCounterNotFound, key));
        var label = (await tracker.TextsAsync(cancellationToken)).Name(counter.Rule?.TextSource, counter.Rule?.Localized, counter.Name).Name;
        character.SetCounter(counter, request.Value, await events.RoundAsync(character, cancellationToken), clock.UtcNow, label);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterDetailDto> EventAsync(Guid currentUserId, Guid characterId, CounterEventRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var on = Enum.Parse<CounterEventKind>(request.On);
        if (!await events.RaiseAsync(character, on, request.Amount, clock.UtcNow, cancellationToken))
        {
            throw AppException.Validation("on", string.Format(Strings.CharCounterNoListener, request.On));
        }

        return await tracker.SaveAsync(character, cancellationToken);
    }
}
