using System.Collections.Concurrent;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Campaigns;

namespace OpenTrpg.Core.Application.Activity;

/// <summary>Kinds of <see cref="ActivityEntry"/>: a die roll or the use of an ability (resource, class action, spell).</summary>
public static class ActivityKinds
{
    public const string Roll = "roll";
    public const string Ability = "ability";

    public static IReadOnlyList<string> All { get; } = [Roll, Ability];
}

/// <summary>
/// Something a player did at the table that the DMs see as it happens ("Karl · Ataque: 18", "Karl usó Furia").
/// Not stored: the feed keeps the last <see cref="ActivityFeed.Capacity"/> of each campaign in memory.
/// </summary>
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

/// <summary>Body of <c>POST /campaigns/{id}/activity</c>: <see cref="Title"/> ("Ataque: Greatsword", "Furia") and the result or detail ("18 (1d20+11: 7)").</summary>
public sealed record LogActivityRequest(Guid? CharacterId, string Kind, string Title, string? Detail);

public sealed class LogActivityRequestValidator : AbstractValidator<LogActivityRequest>
{
    public const int TitleMaxLength = 120;
    public const int DetailMaxLength = 200;

    public LogActivityRequestValidator()
    {
        RuleFor(x => x.Kind).Must(k => ActivityKinds.All.Contains(k))
            .WithMessage($"El tipo debe ser {string.Join(" o ", ActivityKinds.All)}.");
        RuleFor(x => x.Title).NotEmpty().MaximumLength(TitleMaxLength);
        RuleFor(x => x.Detail).MaximumLength(DetailMaxLength);
    }
}

/// <summary>The last entries of each campaign, newest first (a singleton: it lives as long as the server).</summary>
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

/// <summary>
/// A member logs a roll or an ability of one of their characters (DMs: of any character of the campaign); the DMs
/// and the Owner, except the actor, receive <see cref="CampaignEventTypes.ActivityLogged"/>.
/// </summary>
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
            ?? throw AppException.NotFound("La campaña no existe o no tienes acceso.");
        string? name = null;
        if (request.CharacterId is { } characterId)
        {
            var character = await characters.GetWithDetailsAsync(characterId, cancellationToken);
            if (character is null || character.CampaignId != campaignId)
            {
                throw AppException.NotFound("El personaje no existe en la campaña.");
            }

            if (!role.IsAtLeast(CampaignRole.DM) && !character.IsOwnedBy(currentUserId))
            {
                throw AppException.Forbidden("Solo el dueño del personaje o un DM pueden registrar su actividad.");
            }

            name = character.Name;
        }

        var now = clock.UtcNow;
        var entry = new ActivityEntry(Guid.NewGuid(), campaignId, request.CharacterId, name, currentUserId, request.Kind, request.Title.Trim(), request.Detail?.Trim(), now);
        feed.Add(entry);
        var members = await campaigns.ListMembersAsync(campaignId, cancellationToken);
        var e = new CampaignEvent(CampaignEventTypes.ActivityLogged, campaignId, request.CharacterId, entry.Id, now);
        foreach (var dm in members.Where(m => Enum.TryParse<CampaignRole>(m.Role, out var r) && r.IsAtLeast(CampaignRole.DM) && m.UserId != currentUserId))
        {
            await notifier.NotifyUserAsync(dm.UserId, e, cancellationToken);
        }
    }
}

/// <summary><c>GET /campaigns/{id}/activity</c>: the recent activity, newest first (DMs and the Owner).</summary>
public sealed class ListActivityHandler(ActivityFeed feed, ICampaignAccess access)
{
    public async Task<IReadOnlyList<ActivityEntry>> HandleAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        return feed.List(campaignId);
    }
}
