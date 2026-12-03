using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public sealed class CreateRestRequestHandler(
    CharacterLoader characters,
    CampaignSystems systems,
    IRestRequestRepository requests,
    RestRequestLoader loader,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<RestRequestDto> HandleAsync(Guid currentUserId, Guid characterId, CreateRestRequestRequest body, CancellationToken cancellationToken = default)
    {
        var character = (await characters.LoadAsync(characterId, currentUserId, cancellationToken)).Character;
        if (!character.IsOwnedBy(currentUserId))
        {
            throw AppException.Forbidden(Strings.CharacterRestRequestOwnerOnly);
        }

        if (character.Status != CharacterStatus.Active)
        {
            throw AppException.Conflict(Strings.CharacterRestRequestActiveOnly);
        }

        var system = await systems.ForCharacterAsync(character, cancellationToken);
        var kinds = system.Rests.Kinds;
        var kind = kinds.FirstOrDefault(k => string.Equals(k, body.Kind?.Trim(), StringComparison.OrdinalIgnoreCase))
            ?? throw AppException.Validation("kind", string.Format(Strings.CharacterRestKindInvalid, string.Join(Strings.CharacterRestKindsSeparator, kinds.Select(k => k.ToLowerInvariant()))));
        var payload = await system.Rests.ValidateRequestAsync(
            new CharacterRef(character),
            kind,
            JsonFields.ToElement(body.Payload),
            cancellationToken);

        if (await requests.GetPendingAsync(character.Id, cancellationToken) is not null)
        {
            throw AppException.Conflict(Strings.CharacterRestAlreadyPending);
        }

        var now = clock.UtcNow;
        var request = RestRequest.Create(character.CampaignId, character.Id, currentUserId, kind, payload.ToJsonString(), now);
        requests.Add(request);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.RestRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}

public sealed class CancelRestRequestHandler(
    CharacterLoader characters,
    IRestRequestRepository requests,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var character = (await characters.LoadAsync(characterId, currentUserId, cancellationToken)).Character;
        if (!character.IsOwnedBy(currentUserId))
        {
            throw AppException.Forbidden(Strings.CharacterRestCancelOwnerOnly);
        }

        var request = await requests.GetPendingAsync(character.Id, cancellationToken) ?? throw RestRequestErrors.NoPending();
        var now = clock.UtcNow;
        request.Cancel(currentUserId, now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.RestRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
    }
}

public sealed class ListRestRequestsHandler(ICampaignAccess access, IRestRequestRepository requests)
{
    public async Task<IReadOnlyList<RestRequestDto>> HandleAsync(Guid currentUserId, Guid campaignId, string? status, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        RestRequestStatus? statusFilter = null;
        if (!string.IsNullOrEmpty(status))
        {
            statusFilter = EnumNames.TryParse<RestRequestStatus>(status, out var parsed)
                ? parsed
                : throw AppException.Validation("status", string.Format(Strings.CharacterRestStatusInvalid, EnumNames.Describe<RestRequestStatus>()));
        }

        var views = await requests.ListViewsAsync(
            new RestRequestQuery(
                CampaignId: campaignId,
                CharacterOwnerUserId: role.IsAtLeast(CampaignRole.DM) ? null : currentUserId,
                Status: statusFilter),
            cancellationToken);
        return views.Select(RestRequestDto.From).ToList();
    }
}

public sealed class GetRestRequestHandler(IRestRequestRepository requests, ICampaignAccess access)
{
    public async Task<RestRequestDto> HandleAsync(Guid currentUserId, Guid requestId, CancellationToken cancellationToken = default)
    {
        var view = (await requests.ListViewsAsync(new RestRequestQuery(Id: requestId), cancellationToken)).SingleOrDefault()
            ?? throw RestRequestErrors.NotFound();
        var role = await access.GetRoleAsync(view.Request.CampaignId, currentUserId, cancellationToken) ?? throw RestRequestErrors.NotFound();
        if (!role.IsAtLeast(CampaignRole.DM) && view.CharacterOwnerUserId != currentUserId)
        {
            throw AppException.Forbidden(Strings.CharacterRestViewForbidden);
        }

        return RestRequestDto.From(view);
    }
}
