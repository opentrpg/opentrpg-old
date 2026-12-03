using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.LevelGrants;

public sealed record ListLevelGrantsQuery(int? Limit);

public sealed class ListLevelGrantsQueryValidator : AbstractValidator<ListLevelGrantsQuery>
{
    public const int DefaultLimit = 10;
    public const int MaxLimit = 50;

    public ListLevelGrantsQueryValidator()
    {
        RuleFor(x => x.Limit).InclusiveBetween(1, MaxLimit).WithMessage(_ => string.Format(Strings.PartyLevelGrantLimitRange, MaxLimit));
    }
}

public sealed class ListLevelGrantsHandler(PartyLoader party, ILevelGrantRepository grants)
{
    public async Task<IReadOnlyList<LevelGrantDto>> HandleAsync(Guid currentUserId, Guid campaignId, ListLevelGrantsQuery query, CancellationToken cancellationToken = default)
    {
        await party.RequireDmAsync(campaignId, currentUserId, cancellationToken);
        var views = await grants.ListByCampaignAsync(campaignId, query.Limit ?? ListLevelGrantsQueryValidator.DefaultLimit, cancellationToken);
        return views.Select(LevelGrantDto.From).ToList();
    }
}

public sealed class MarkLevelGrantSeenHandler(
    ICharacterRepository characters,
    ICampaignAccess access,
    ICampaignRepository campaigns,
    ILevelGrantRepository grants,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task HandleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var ownership = await characters.GetOwnershipAsync(characterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        if (await access.GetRoleAsync(ownership.CampaignId, currentUserId, cancellationToken) is null)
        {
            throw CharacterErrors.CharacterNotFound();
        }

        if (ownership.OwnerUserId != currentUserId)
        {
            throw AppException.Forbidden(Strings.CharLevelGrantSeenForbidden);
        }

        var now = clock.UtcNow;
        var seen = (await grants.ListOpenAsync([characterId], cancellationToken)).Where(g => g.MarkSeen(now)).ToList();
        if (seen.Count == 0)
        {
            return;
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.NotifyDmsAsync(campaigns, new CampaignEvent(Dnd5eEventTypes.LevelUpSeen, ownership.CampaignId, characterId, seen[0].Id, now), cancellationToken);
    }
}
