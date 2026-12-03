using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class CompanionTrackingHandler(
    CharacterTracker tracker,
    CompanionPlanner planner,
    ICharacterCompanionRepository companions,
    IUnitOfWork unitOfWork,
    IDateTimeProvider clock)
{
    private const int ImprovementPoints = 2;

    public async Task<CharacterDetailDto> TrackHitPointsAsync(Guid currentUserId, Guid characterId, CompanionHpRequest request, CancellationToken cancellationToken = default, Guid? companionId = null)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var companion = await FindAsync(character.Id, companionId, cancellationToken);
        var owner = await planner.OwnerAsync(character, await planner.GrantAsync(character, cancellationToken), cancellationToken);
        var max = await planner.MaxHitPointsAsync(companion, owner, cancellationToken);
        companion.TrackHitPoints(request.Delta, request.Current, max, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterDetailDto> ImproveAsync(Guid currentUserId, Guid characterId, Guid companionId, CompanionImprovementsRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        var character = loaded.Character;
        var companion = await FindAsync(character.Id, companionId, cancellationToken);
        var grant = await planner.GrantAsync(character, cancellationToken) ?? throw CompanionPlanner.NoCompanionFeature();
        if (!grant.Rule.ImprovesWithOwner)
        {
            throw AppException.Conflict(Strings.CharCompanionNoImprovements);
        }

        var bonuses = request.Bonuses ?? new Dictionary<string, int>();
        var earned = CompanionPlanner.ImprovementsEarned(character, companion);
        var points = bonuses.Values.Sum();
        if (bonuses.Any(b => !Abilities.IsValid(b.Key) || b.Value < 0) || points % ImprovementPoints != 0 || points > earned * ImprovementPoints)
        {
            throw AppException.Validation("bonuses", string.Format(Strings.CharCompanionImprovementsShape, earned * ImprovementPoints));
        }

        var lowered = companion.AbilityBonuses.Any(b => bonuses.GetValueOrDefault(b.Key) < b.Value);
        if (lowered && character.ResolveSheetEdit(currentUserId, loaded.IsDm) != SheetEditMode.Direct)
        {
            throw AppException.Forbidden(Strings.CharCompanionImprovementsDmOnly);
        }

        companion.SetAbilityBonuses(bonuses, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task DeleteAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default, Guid? companionId = null)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        if (companionId is null && !loaded.IsDm)
        {
            throw AppException.Forbidden(Strings.CharCompanionDmOnlyRemove);
        }

        var companion = await FindAsync(loaded.Character.Id, companionId, cancellationToken);
        companions.Remove(companion);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await tracker.NotifyAsync(loaded.Character, cancellationToken);
    }

    private async Task<CharacterCompanion> FindAsync(Guid characterId, Guid? companionId, CancellationToken cancellationToken) =>
        companionId is { } id
            ? (await companions.ListByCharacterAsync(characterId, cancellationToken)).FirstOrDefault(c => c.Id == id) ?? throw CompanionPlanner.NoCompanion()
            : await companions.GetByCharacterAsync(characterId, cancellationToken) ?? throw CompanionPlanner.NoCompanion();
}
