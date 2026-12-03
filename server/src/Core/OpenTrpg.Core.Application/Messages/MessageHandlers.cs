using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Messages;
using FluentValidation;
using OpenTrpg.Core.Application.Resources;

namespace OpenTrpg.Core.Application.Messages;

public sealed record MessageDto(
    Guid Id,
    Guid CampaignId,
    Guid SenderUserId,
    string SenderDisplayName,
    Guid RecipientUserId,
    Guid CharacterId,
    string CharacterName,
    string Body,
    DateTimeOffset SentAt,
    DateTimeOffset? ReadAt)
{
    public static MessageDto From(DirectMessageView view)
    {
        var m = view.Message;
        return new MessageDto(m.Id, m.CampaignId, m.SenderUserId, view.SenderDisplayName, m.RecipientUserId, m.CharacterId, view.CharacterName, m.Body, m.SentAt, m.ReadAt);
    }
}

public sealed record UnreadCountDto(int Count);

public sealed record SendMessageRequest(IReadOnlyList<Guid> CharacterIds, string Body);

public sealed class SendMessageRequestValidator : AbstractValidator<SendMessageRequest>
{
    public const int MaxRecipients = 50;

    public SendMessageRequestValidator()
    {
        RuleFor(x => x.CharacterIds)
            .NotNull().WithMessage(_ => Strings.MessageRecipientsRequired)
            .Must(ids => ids is { Count: > 0 and <= MaxRecipients }).WithMessage(_ => string.Format(Strings.MessageRecipientsCount, MaxRecipients))
            .Must(ids => ids is null || ids.All(id => id != Guid.Empty)).WithMessage(_ => Strings.MessageRecipientsInvalid);
        RuleFor(x => x.Body)
            .Must(b => !string.IsNullOrWhiteSpace(b)).WithMessage(_ => Strings.MessageBodyEmpty)
            .Must(b => b is null || b.Trim().Length <= DirectMessage.BodyMaxLength)
            .WithMessage(_ => string.Format(Strings.MessageBodyTooLong, DirectMessage.BodyMaxLength));
    }
}

public sealed record ListMessagesQuery(bool? UnreadOnly, int? Limit);

public sealed class ListMessagesQueryValidator : AbstractValidator<ListMessagesQuery>
{
    public const int DefaultLimit = 50;
    public const int MaxLimit = 200;

    public ListMessagesQueryValidator()
    {
        RuleFor(x => x.Limit).InclusiveBetween(1, MaxLimit).WithMessage(_ => string.Format(Strings.MessageLimitRange, MaxLimit));
    }
}

public static class MessageErrors
{
    public static AppException MessageNotFound() => AppException.NotFound(Strings.MessageNotFound);
}

public sealed class SendMessageHandler(
    ICampaignAccess access,
    ICharacterRepository characters,
    IDirectMessageRepository messages,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<IReadOnlyList<MessageDto>> HandleAsync(Guid currentUserId, Guid campaignId, SendMessageRequest request, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var byId = (await characters.ListByCampaignAsync(campaignId, cancellationToken)).ToDictionary(c => c.Id);
        var now = clock.UtcNow;

        var created = new List<DirectMessage>();
        foreach (var characterId in request.CharacterIds.Distinct())
        {
            var character = byId.GetValueOrDefault(characterId) ?? throw CharacterErrors.CharacterNotFound();
            var recipient = character.OwnerUserId
                ?? throw AppException.Validation("characterIds", string.Format(Strings.MessageCharacterHasNoPlayer, character.Name));
            created.Add(DirectMessage.Create(campaignId, currentUserId, recipient, character.Id, request.Body, now));
        }

        foreach (var message in created)
        {
            messages.Add(message);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var message in created)
        {
            await notifier.NotifyUserAsync(
                message.RecipientUserId,
                new CampaignEvent(CampaignEventTypes.MessageReceived, campaignId, message.CharacterId, message.Id, now),
                cancellationToken);
        }

        var views = await messages.ListViewsAsync(created.Select(m => m.Id).ToList(), cancellationToken);
        return views.Select(MessageDto.From).ToList();
    }
}

public sealed class ListMessagesHandler(ICampaignAccess access, IDirectMessageRepository messages)
{
    public async Task<IReadOnlyList<MessageDto>> HandleAsync(Guid currentUserId, Guid campaignId, ListMessagesQuery query, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        var unreadOnly = query.UnreadOnly ?? false;
        var limit = query.Limit ?? ListMessagesQueryValidator.DefaultLimit;
        var views = role.IsAtLeast(CampaignRole.DM)
            ? await messages.ListSentAsync(campaignId, currentUserId, unreadOnly, limit, cancellationToken)
            : await messages.ListForRecipientAsync(campaignId, currentUserId, unreadOnly, limit, cancellationToken);
        return views.Select(MessageDto.From).ToList();
    }
}

public sealed class GetUnreadCountHandler(ICampaignAccess access, IDirectMessageRepository messages)
{
    public async Task<UnreadCountDto> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var role = await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        return role.IsAtLeast(CampaignRole.DM)
            ? new UnreadCountDto(0)
            : new UnreadCountDto(await messages.CountUnreadAsync(campaignId, currentUserId, cancellationToken));
    }
}

public sealed class MarkMessageReadHandler(
    ICampaignAccess access,
    IDirectMessageRepository messages,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<MessageDto> HandleAsync(Guid currentUserId, Guid messageId, CancellationToken cancellationToken = default)
    {
        var message = await messages.GetAsync(messageId, cancellationToken) ?? throw MessageErrors.MessageNotFound();
        if (await access.GetRoleAsync(message.CampaignId, currentUserId, cancellationToken) is null)
        {
            throw MessageErrors.MessageNotFound();
        }

        if (message.RecipientUserId != currentUserId)
        {
            throw AppException.Forbidden(Strings.MessageOnlyRecipientCanMarkRead);
        }

        var now = clock.UtcNow;
        var firstRead = !message.IsRead;
        message.MarkRead(now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        if (firstRead)
        {
            await notifier.NotifyUserAsync(message.SenderUserId, new CampaignEvent(CampaignEventTypes.MessageRead, message.CampaignId, message.CharacterId, message.Id, now), cancellationToken);
        }

        return MessageDto.From((await messages.ListViewsAsync([message.Id], cancellationToken)).Single());
    }
}
