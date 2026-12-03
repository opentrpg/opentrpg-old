using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record OpenSeatDto(string Key, string Role, IReadOnlyList<string> Sizes, int? FromLevel);

public sealed record OpenSeatEntityDto(Guid EntityId, string Name, Guid OwnerCharacterId, string OwnerCharacterName, string Kind, IReadOnlyList<OpenSeatDto> Seats);

public sealed class EntityOpenSeats(
    ICampaignAccess access,
    CatalogScopeContext scope,
    EntityPlanner planner,
    ICharacterEntityRepository entities,
    IDnd5eCharacterRepository characters)
{
    public async Task<IReadOnlyList<OpenSeatEntityDto>> ListAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        if (await access.GetRoleAsync(campaignId, currentUserId, cancellationToken) is null)
        {
            throw AppException.Forbidden(Strings.CharEntityOpenSeatsMembersOnly);
        }

        await scope.UseCampaignAsync(campaignId, cancellationToken);
        var vehicles = (await entities.ListByCampaignAsync(campaignId, cancellationToken))
            .Where(e => !e.IsForm && e.Status == EntityStatus.Active)
            .ToList();
        var occupants = await entities.ListOccupantsAsync([.. vehicles.Select(v => v.Id)], cancellationToken);
        var result = new List<OpenSeatEntityDto>();
        foreach (var vehicle in vehicles)
        {
            if (await characters.GetWithDetailsAsync(vehicle.CharacterId, cancellationToken) is not { } owner
                || await planner.RuleAsync(vehicle, cancellationToken, owner) is not { BlocksEntering: false } rule)
            {
                continue;
            }

            var level = await planner.OwnerLevelAsync(vehicle, owner, cancellationToken);
            var seats = rule.SeatsOrSelf
                .Where(s => s.AvailableAt(level) && occupants.Count(o => o.EntityId == vehicle.Id && o.SeatKey == s.Key) < s.Count)
                .Select(s => new OpenSeatDto(s.Key, EntityViews.Name(s.Role), s.Sizes, s.FromLevel))
                .ToList();
            if (seats.Count > 0)
            {
                result.Add(new OpenSeatEntityDto(vehicle.Id, vehicle.Name, owner.Id, owner.Name, EntityViews.Name(vehicle.Kind), seats));
            }
        }

        return result;
    }
}
