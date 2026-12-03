using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityPermissionsDto(bool CanRepair, bool CanSeat, bool CanInstall, bool CanToggle)
{
    public static EntityPermissionsDto None { get; } = new(false, false, false, false);
}

public sealed class EntityPermissions(IRequestUser requestUser, ICampaignAccess access)
{
    private readonly Dictionary<Guid, bool> dmByCampaign = [];

    public async Task<EntityPermissionsDto> ForAsync(CharacterEntity entity, EntityRule? rule, Dnd5eCharacter owner, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(entity);
        ArgumentNullException.ThrowIfNull(owner);
        if (requestUser.UserId is not { } userId)
        {
            return EntityPermissionsDto.None;
        }

        if (!dmByCampaign.TryGetValue(entity.CampaignId, out var isDm))
        {
            isDm = (await access.GetRoleAsync(entity.CampaignId, userId, cancellationToken))?.IsAtLeast(CampaignRole.DM) ?? false;
            dmByCampaign[entity.CampaignId] = isDm;
        }

        var ownerPlayer = owner.IsOwnedBy(userId);
        var manage = isDm || ownerPlayer;
        var install = isDm || (ownerPlayer && rule is not null && entity.WindowOpen(rule));
        return new EntityPermissionsDto(manage, manage, install, manage);
    }
}
