using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class CounterEvents(ICharacterSheetService sheets, IEncounterRepository encounters)
{
    public async Task<bool> RaiseAsync(Dnd5eCharacter character, CounterEventKind on, int amount, DateTimeOffset now, CancellationToken cancellationToken, int? round = null)
    {
        ArgumentNullException.ThrowIfNull(character);
        if (amount <= 0)
        {
            return false;
        }

        var listening = (await sheets.CalculateAsync(character, cancellationToken)).Counters.Where(c => c.Sources.Contains(on)).ToList();
        if (listening.Count == 0)
        {
            return false;
        }

        var at = round ?? await RoundAsync(character, cancellationToken);
        foreach (var counter in listening)
        {
            character.AddToCounter(counter, amount, at, now);
        }

        return true;
    }

    public async Task<int?> RoundAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        return await encounters.GetAsync(character.CampaignId, cancellationToken) is { } encounter
            && encounter.Combatants.Any(c => c.CharacterId == character.Id)
            ? encounter.Round
            : null;
    }
}
