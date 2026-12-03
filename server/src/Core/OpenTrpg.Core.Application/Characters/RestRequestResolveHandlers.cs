using System.Text.Json;
using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Characters;

public sealed class ApproveRestRequestHandler(
    RestRequestLoader loader,
    ICharacterRepository characters,
    CampaignSystems systems,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<RestRequestDto> HandleAsync(Guid currentUserId, Guid requestId, ResolveRestRequestRequest? body, CancellationToken cancellationToken = default)
    {
        var (request, role) = await loader.LoadAsync(requestId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM))
        {
            throw AppException.Forbidden(Strings.CharacterRestApproveDmOnly);
        }

        if (!request.IsPending)
        {
            throw AppException.Conflict(Strings.CharacterRestNoLongerPending);
        }

        var character = await characters.GetWithDetailsAsync(request.CharacterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        var now = clock.UtcNow;
        using (var payload = JsonDocument.Parse(request.PayloadJson))
        {
            await system.Rests.ApplyAsync(new CharacterRef(character), request.Kind, payload.RootElement, now, cancellationToken);
        }

        request.Approve(currentUserId, body?.Comment, now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.RestRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        await notifier.CharacterUpdatedAsync(request.CampaignId, request.CharacterId, now, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}

public sealed class RejectRestRequestHandler(RestRequestLoader loader, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<RestRequestDto> HandleAsync(Guid currentUserId, Guid requestId, ResolveRestRequestRequest? body, CancellationToken cancellationToken = default)
    {
        var (request, role) = await loader.LoadAsync(requestId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM))
        {
            throw AppException.Forbidden(Strings.CharacterRestRejectDmOnly);
        }

        var now = clock.UtcNow;
        request.Reject(currentUserId, body?.Comment, now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.RestRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}
