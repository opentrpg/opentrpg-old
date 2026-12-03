using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Party;

public sealed class PartyLoader(ICampaignAccess access, ICharacterRepository characters)
{
    public const int MaxCharacters = 100;

    public Task RequireDmAsync(Guid campaignId, Guid actorUserId, CancellationToken cancellationToken) =>
        access.RequireAsync(campaignId, actorUserId, CampaignRole.DM, cancellationToken);

    public async Task<IReadOnlyList<Character>> LoadAsync(Guid campaignId, Guid actorUserId, CancellationToken cancellationToken)
    {
        await RequireDmAsync(campaignId, actorUserId, cancellationToken);
        return await characters.ListActiveAsync(campaignId, cancellationToken);
    }

    public static IReadOnlyList<Character> Select(IReadOnlyList<Character> party, IReadOnlyCollection<Guid>? ids) =>
        Select(party, ids, c => c.Id, c => c.IsPlayerCharacter);

    public static IReadOnlyList<T> Select<T>(
        IReadOnlyList<T> party,
        IReadOnlyCollection<Guid>? ids,
        Func<T, Guid> idOf,
        Func<T, bool> isPlayerCharacter)
    {
        if (ids is null || ids.Count == 0)
        {
            return party.Where(isPlayerCharacter).ToList();
        }

        var byId = party.ToDictionary(idOf);
        return ids.Distinct().Select(id => byId.GetValueOrDefault(id) ?? throw CharacterErrors.CharacterNotFound()).ToList();
    }
}
