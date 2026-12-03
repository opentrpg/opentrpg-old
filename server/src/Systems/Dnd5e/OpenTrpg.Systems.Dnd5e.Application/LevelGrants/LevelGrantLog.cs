using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.LevelGrants;

public sealed record LevelGrantDto(
    Guid Id,
    Guid CharacterId,
    string CharacterName,
    int Level,
    Guid GrantedByUserId,
    DateTimeOffset GrantedAt,
    DateTimeOffset? SeenAt,
    DateTimeOffset? CompletedAt)
{
    public static LevelGrantDto From(LevelGrantView view)
    {
        var g = view.Grant;
        return new LevelGrantDto(g.Id, g.CharacterId, view.CharacterName, g.Level, g.GrantedByUserId, g.GrantedAt, g.SeenAt, g.CompletedAt);
    }
}

public sealed class LevelGrantLog(ILevelGrantRepository grants)
{
    public async Task RecordAsync(IReadOnlyList<Dnd5eCharacter> granted, Guid grantedByUserId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await RemoveOpenAsync(granted, cancellationToken);
        foreach (var character in granted.Where(c => c.PendingLevelUpTo is not null))
        {
            grants.Add(LevelGrant.Create(character.CampaignId, character.Id, character.PendingLevelUpTo!.Value, grantedByUserId, now));
        }
    }

    public async Task RemoveOpenAsync(IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken)
    {
        foreach (var grant in await grants.ListOpenAsync(characters.Select(c => c.Id).ToList(), cancellationToken))
        {
            grants.Remove(grant);
        }
    }

    public async Task CompleteAsync(Guid characterId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        foreach (var grant in await grants.ListOpenAsync([characterId], cancellationToken))
        {
            grant.Complete(now);
        }
    }
}
