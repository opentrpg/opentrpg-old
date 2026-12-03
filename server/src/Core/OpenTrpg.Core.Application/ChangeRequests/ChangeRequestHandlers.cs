using OpenTrpg.Core.Application.Resources;
using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;

namespace OpenTrpg.Core.Application.ChangeRequests;

public sealed class ListChangeRequestsHandler(ICampaignAccess access, IChangeRequestRepository changeRequests, CampaignSystems systems)
{
    public async Task<IReadOnlyList<ChangeRequestDto>> HandleAsync(Guid currentUserId, Guid campaignId, string? status, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);

        ChangeRequestStatus? statusFilter = null;
        if (!string.IsNullOrEmpty(status))
        {
            statusFilter = EnumNames.TryParse<ChangeRequestStatus>(status, out var parsed)
                ? parsed
                : throw AppException.Validation("status", string.Format(Strings.ChangeRequestStatusInvalid, EnumNames.Describe<ChangeRequestStatus>()));
        }

        var views = await changeRequests.ListViewsAsync(
            new ChangeRequestQuery(
                CampaignId: campaignId,
                RequestedByUserId: role.IsAtLeast(CampaignRole.DM) ? null : currentUserId,
                Status: statusFilter),
            cancellationToken);
        var system = await systems.ForCampaignAsync(campaignId, cancellationToken);
        return views.Select(v => ChangeRequestDto.From(v, system)).ToList();
    }
}

public sealed class ChangeRequestLoader(IChangeRequestRepository changeRequests, ICampaignAccess access, CampaignSystems systems)
{
    public async Task<(ChangeRequestView View, CampaignRole Role)> LoadViewAsync(Guid requestId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: requestId), cancellationToken)).SingleOrDefault()
            ?? throw CharacterErrors.ChangeRequestNotFound();
        var role = await access.GetRoleAsync(view.Request.CampaignId, actorUserId, cancellationToken)
            ?? throw CharacterErrors.ChangeRequestNotFound();
        return (view, role);
    }

    public async Task<(ChangeRequest Request, CampaignRole Role)> LoadAsync(Guid requestId, Guid actorUserId, CancellationToken cancellationToken)
    {
        var request = await changeRequests.GetByIdAsync(requestId, cancellationToken) ?? throw CharacterErrors.ChangeRequestNotFound();
        var role = await access.GetRoleAsync(request.CampaignId, actorUserId, cancellationToken)
            ?? throw CharacterErrors.ChangeRequestNotFound();
        return (request, role);
    }

    public async Task<ChangeRequestDto> ToDtoAsync(Guid requestId, CancellationToken cancellationToken) =>
        await ToDtoAsync((await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: requestId), cancellationToken)).Single(), cancellationToken);

    public async Task<ChangeRequestDto> ToDtoAsync(ChangeRequestView view, CancellationToken cancellationToken) =>
        ChangeRequestDto.From(view, await systems.ForCampaignAsync(view.Request.CampaignId, cancellationToken));
}

public sealed class GetChangeRequestHandler(ChangeRequestLoader loader)
{
    public async Task<ChangeRequestDto> HandleAsync(Guid currentUserId, Guid requestId, CancellationToken cancellationToken = default)
    {
        var (view, role) = await loader.LoadViewAsync(requestId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM) && view.Request.RequestedByUserId != currentUserId && view.CharacterOwnerUserId != currentUserId)
        {
            throw AppException.Forbidden(Strings.ChangeRequestViewForbidden);
        }

        return await loader.ToDtoAsync(view, cancellationToken);
    }
}

public sealed record ApproveChangeRequestRequest(string? Comment);

public sealed class ApproveChangeRequestRequestValidator : AbstractValidator<ApproveChangeRequestRequest>
{
    public ApproveChangeRequestRequestValidator()
    {
        RuleFor(x => x.Comment).MaximumLength(ChangeRequest.CommentMaxLength)
            .WithMessage(_ => string.Format(Strings.ChangeRequestCommentTooLong, ChangeRequest.CommentMaxLength));
    }
}

public sealed class ApproveChangeRequestHandler(
    ChangeRequestLoader loader,
    ICharacterRepository characters,
    CampaignSystems systems,
    CharacterActivation activation,
    InventoryOperations inventory,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<ChangeRequestDto> HandleAsync(Guid currentUserId, Guid requestId, ApproveChangeRequestRequest? body, CancellationToken cancellationToken = default)
    {
        var (request, role) = await loader.LoadAsync(requestId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM))
        {
            throw AppException.Forbidden(Strings.ChangeRequestApproveForbidden);
        }

        if (!request.IsPending)
        {
            throw AppException.Conflict(Strings.ChangeRequestNotPending);
        }

        var character = await characters.GetWithDetailsAsync(request.CharacterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        var reference = new CharacterRef(character);
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        var now = clock.UtcNow;
        switch (request.Type)
        {
            case ChangeRequestTypes.Activate:
                await activation.ActivateAsync(reference, system, now, cancellationToken);
                break;
            case ChangeRequestTypes.AddItem or ChangeRequestTypes.CustomItem or ChangeRequestTypes.RemoveItem or ChangeRequestTypes.AdjustMoney:
                await inventory.ApplyApprovedAsync(character, request, now, cancellationToken);

                await system.Items.OnInventoryChangedAsync(reference, new InventoryChange(InventoryChangeKinds.Approved), cancellationToken);
                break;
            case var type when system.ChangeRequests.Types.Contains(type):
                using (var payload = JsonDocument.Parse(request.PayloadJson))
                {
                    await system.ChangeRequests.ApplyAsync(reference, type, payload.RootElement, now, cancellationToken);
                }

                break;
            default:
                throw AppException.Conflict(Strings.ChangeRequestKindUnsupported);
        }

        request.Approve(currentUserId, body?.Comment, now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        await notifier.CharacterUpdatedAsync(request.CampaignId, request.CharacterId, now, cancellationToken);
        await notifier.ChangeRequestResolvedAsync(request.RequestedByUserId, request.CampaignId, request.CharacterId, request.Id, now, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}

public sealed record RejectChangeRequestRequest(string Comment);

public sealed class RejectChangeRequestRequestValidator : AbstractValidator<RejectChangeRequestRequest>
{
    public RejectChangeRequestRequestValidator()
    {
        RuleFor(x => x.Comment)
            .Must(c => !string.IsNullOrWhiteSpace(c)).WithMessage(_ => Strings.ChangeRequestRejectReasonRequired)
            .MaximumLength(ChangeRequest.CommentMaxLength)
            .WithMessage(_ => string.Format(Strings.ChangeRequestCommentTooLong, ChangeRequest.CommentMaxLength));
    }
}

public sealed class RejectChangeRequestHandler(ChangeRequestLoader loader, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<ChangeRequestDto> HandleAsync(Guid currentUserId, Guid requestId, RejectChangeRequestRequest body, CancellationToken cancellationToken = default)
    {
        var (request, role) = await loader.LoadAsync(requestId, currentUserId, cancellationToken);
        if (!role.IsAtLeast(CampaignRole.DM))
        {
            throw AppException.Forbidden(Strings.ChangeRequestRejectForbidden);
        }

        request.Reject(currentUserId, body.Comment, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, clock.UtcNow, cancellationToken);
        await notifier.ChangeRequestResolvedAsync(request.RequestedByUserId, request.CampaignId, request.CharacterId, request.Id, clock.UtcNow, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}

public sealed class CancelChangeRequestHandler(ChangeRequestLoader loader, IUnitOfWork unitOfWork, ICampaignNotifier notifier, IDateTimeProvider clock)
{
    public async Task<ChangeRequestDto> HandleAsync(Guid currentUserId, Guid requestId, CancellationToken cancellationToken = default)
    {
        var (request, _) = await loader.LoadAsync(requestId, currentUserId, cancellationToken);
        request.Cancel(currentUserId, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(request.CampaignId, request.CharacterId, request.Id, clock.UtcNow, cancellationToken);
        return await loader.ToDtoAsync(request.Id, cancellationToken);
    }
}
