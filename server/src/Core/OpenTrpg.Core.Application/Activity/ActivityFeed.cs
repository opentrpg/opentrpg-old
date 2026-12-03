using OpenTrpg.Core.Application.Resources;
using System.Collections.Concurrent;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Activity;

public static class ActivityKinds
{
    public const string Roll = "roll";
    public const string Ability = "ability";

    public static IReadOnlyList<string> All { get; } = [Roll, Ability];
}

public sealed record ActivityEntry(
    Guid Id,
    Guid CampaignId,
    Guid? CharacterId,
    string? CharacterName,
    Guid ActorUserId,
    string Kind,
    string Title,
    string? Detail,
    DateTimeOffset At);

public sealed record LogActivityRequest(Guid? CharacterId, string Kind, string Title, string? Detail);

public sealed class LogActivityRequestValidator : AbstractValidator<LogActivityRequest>
{
    public const int TitleMaxLength = 120;
    public const int DetailMaxLength = 200;

    public LogActivityRequestValidator()
    {
        RuleFor(x => x.Kind).Must(k => ActivityKinds.All.Contains(k))
            .WithMessage(_ => string.Format(Strings.ActivityKindInvalid, ActivityKinds.Roll, ActivityKinds.Ability));
        RuleFor(x => x.Title).NotEmpty().MaximumLength(TitleMaxLength);
        RuleFor(x => x.Detail).MaximumLength(DetailMaxLength);
    }
}

public sealed class ActivityFeed
{
    public const int Capacity = 200;

    private readonly ConcurrentDictionary<Guid, LinkedList<ActivityEntry>> _byCampaign = new();

    public void Add(ActivityEntry entry)
    {
        var list = _byCampaign.GetOrAdd(entry.CampaignId, _ => new LinkedList<ActivityEntry>());
        lock (list)
        {
            list.AddFirst(entry);
            while (list.Count > Capacity)
            {
                list.RemoveLast();
            }
        }
    }

    public IReadOnlyList<ActivityEntry> List(Guid campaignId)
    {
        if (!_byCampaign.TryGetValue(campaignId, out var list))
        {
            return [];
        }

        lock (list)
        {
            return list.ToList();
        }
    }
}

public sealed class LogActivityHandler(
    ActivityFeed feed,
    ICampaignAccess access,
    ICampaignRepository campaigns,
    ICharacterRepository characters,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid campaignId, LogActivityRequest request, CancellationToken cancellationToken = default)
    {
        var role = await access.GetRoleAsync(campaignId, currentUserId, cancellationToken)
            ?? throw AppException.NotFound(Strings.ActivityCampaignNotFound);
        string? name = null;
        if (request.CharacterId is { } characterId)
        {
            var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
            if (character is null || character.CampaignId != campaignId)
            {
                throw AppException.NotFound(Strings.ActivityCharacterNotFound);
            }

            if (!role.IsAtLeast(CampaignRole.DM) && !character.IsOwnedBy(currentUserId))
            {
                throw AppException.Forbidden(Strings.ActivityLogForbidden);
            }

            name = character.Name;
        }

        var now = clock.UtcNow;
        var entry = new ActivityEntry(Guid.NewGuid(), campaignId, request.CharacterId, name, currentUserId, request.Kind, request.Title.Trim(), request.Detail?.Trim(), now);
        feed.Add(entry);
        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        var e = new CampaignEvent(CampaignEventTypes.ActivityLogged, campaignId, request.CharacterId, entry.Id, now);
        var dms = members
            .Where(m => Enum.TryParse<CampaignRole>(m.Role, out var r) && r.IsAtLeast(CampaignRole.DM) && m.UserId != currentUserId)
            .Select(m => m.UserId)
            .ToList();
        await notifier.NotifyUsersAsync(dms, e, cancellationToken);
    }
}

public sealed class ListActivityHandler(ActivityFeed feed, ICampaignAccess access)
{
    public async Task<IReadOnlyList<ActivityEntry>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        return feed.List(campaignId);
    }
}
