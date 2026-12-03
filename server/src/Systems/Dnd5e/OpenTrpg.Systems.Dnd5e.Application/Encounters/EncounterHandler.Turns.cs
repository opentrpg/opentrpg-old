using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

public sealed partial class EncounterHandler
{
    public async Task<EncounterDto> TurnAsync(Guid currentUserId, Guid campaignId, EncounterTurnRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        var recharged = new List<Dnd5eCharacter>();
        if (request.Direction == "next")
        {
            var round = encounter.Round;
            encounter.NextTurn(now);
            recharged = RechargeTurn(encounter, characters, encounter.Round > round, now);
        }
        else
        {
            encounter.PreviousTurn(now);
        }

        var result = await SaveAsync(encounter, characters, now, cancellationToken);
        foreach (var character in recharged)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return result;
    }

    private static List<Dnd5eCharacter> RechargeTurn(Dnd5eEncounter encounter, IReadOnlyList<Dnd5eCharacter> characters, bool newRound, DateTimeOffset now)
    {
        var active = encounter.Combatants.FirstOrDefault(c => c.Id == encounter.ActiveCombatantId)?.CharacterId;
        var fighters = encounter.Combatants.Select(c => c.CharacterId).OfType<Guid>().ToHashSet();
        var recharged = new List<Dnd5eCharacter>();
        foreach (var character in characters.Where(c => fighters.Contains(c.Id)))
        {
            var scope = new HashSet<RechargeKind>();
            if (newRound)
            {
                scope.UnionWith(RechargeScopes.RoundStart);
            }

            if (character.Id == active)
            {
                scope.UnionWith(RechargeScopes.TurnStart);
            }

            var reset = newRound && character.ResetIdleCounters(encounter.Round, now);
            var ended = character.EndStatesOn(PanelKinds.EndsOnTurn, now);
            if ((scope.Count > 0 && character.Recharge(scope, now) > 0) || reset || ended)
            {
                recharged.Add(character);
            }
        }

        return recharged;
    }
}
