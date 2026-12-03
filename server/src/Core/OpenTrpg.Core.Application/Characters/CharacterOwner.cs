using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Characters;

public sealed class CharacterOwnerRules(ICampaignAccess access, ICharacterRepository characters)
{
    public async Task EnsurePlayerAsync(Guid campaignId, Guid ownerUserId, CancellationToken cancellationToken = default)
    {
        var role = await access.GetRoleAsync(campaignId, ownerUserId, cancellationToken)
            ?? throw AppException.Validation("ownerUserId", Strings.CharacterOwnerMustBeMember);
        if (role != CampaignRole.Player)
        {
            throw AppException.Validation("ownerUserId", Strings.CharacterOwnerMustBePlayer);
        }
    }

    public async Task EnsureOwnsNoCharactersAsync(Guid campaignId, Guid userId, string displayName, CancellationToken cancellationToken = default)
    {
        var names = await characters.ListNamesOwnedByAsync(campaignId, userId, cancellationToken);
        if (names.Count > 0)
        {
            throw AppException.Conflict(
                string.Format(Strings.CharacterMemberOwnsCharacters, displayName, string.Join(", ", names)),
                "member-owns-characters");
        }
    }
}

public sealed record SetCharacterOwnerRequest
{
    public Optional<Guid?> OwnerUserId { get; init; }
}

public sealed class SetCharacterOwnerHandler(
    CharacterLoader loader,
    CharacterOwnerRules rules,
    CharacterViews views,
    IDirectMessageRepository messages,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, SetCharacterOwnerRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        if (!loaded.IsDm)
        {
            throw AppException.Forbidden(Strings.CharacterOwnerChangeDmOnly);
        }

        if (!request.OwnerUserId.IsSet)
        {
            throw AppException.Validation("ownerUserId", Strings.CharacterOwnerRequired);
        }

        var character = loaded.Character;
        if (request.OwnerUserId.Value is { } ownerId)
        {
            await rules.EnsurePlayerAsync(character.CampaignId, ownerId, cancellationToken);
        }

        if (character.IsAwaitingAssignment && request.OwnerUserId.Value is { } newOwner)
        {
            foreach (var message in await messages.ListByCharacterAsync(character.Id, cancellationToken))
            {
                message.Readdress(newOwner);
            }
        }

        character.ChangeOwner(request.OwnerUserId.Value, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
        return await views.BuildDetailAsync(character, cancellationToken);
    }
}
