using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed class ResourceHandler(CharacterTracker tracker, IUnitOfWork unitOfWork, IDateTimeProvider clock, IDiceRoller dice)
{
    public static string AutoResourceRestoreForbidden => Strings.CharTrackAutoResourceRestoreForbidden;

    public async Task<CharacterDetailDto> SpendAsync(Guid currentUserId, Guid characterId, Guid resourceId, AmountRequest? request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var resource = character.Resources.FirstOrDefault(r => r.Id == resourceId);
        int? cap = null;
        if (resource is { IsAuto: true })
        {
            var sheet = await tracker.SheetAsync(character, cancellationToken);
            cap = CharacterSheetService.AutoResourceTemplates(character, sheet).FirstOrDefault(t => t.Key == resource.Key)?.Spend?.Max;
        }

        character.SpendResource(resourceId, request?.Amount ?? 1, clock.UtcNow, cap);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterDetailDto> RestoreAsync(Guid currentUserId, Guid characterId, Guid resourceId, AmountRequest? request, CancellationToken cancellationToken = default)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        var character = loaded.Character;
        var resource = character.Resources.FirstOrDefault(r => r.Id == resourceId);
        if (resource is { IsAuto: true })
        {
            var sheet = await tracker.SheetAsync(character, cancellationToken);
            if (!loaded.IsDm && CharacterSheetService.AutoResourceTemplates(character, sheet).FirstOrDefault(t => t.Key == resource.Key) is not { PlayerRestore: true })
            {
                throw AppException.Forbidden(AutoResourceRestoreForbidden);
            }
        }

        character.RestoreResource(resourceId, request?.Amount ?? 1, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterResourceDto> AddAsync(Guid currentUserId, Guid characterId, AddResourceRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var resource = character.AddManualResource(request.Name, request.Max, EnumNames.Parse<RechargeKind>(request.Recharge), clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await tracker.NotifyAsync(character, cancellationToken);
        return CharacterResourceDto.From(resource);
    }

    public async Task<CharacterDetailDto> RechargeOnInitiativeAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.RechargeOnInitiative(clock.UtcNow, dice);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<RechargeRollResultDto> RollRechargeAsync(Guid currentUserId, Guid characterId, Guid resourceId, RechargeRollRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var resource = character.Resources.FirstOrDefault(r => r.Id == resourceId)
            ?? throw AppException.NotFound(Strings.CharTrackResourceNotFound);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var roll = CharacterSheetService.AutoResourceTemplates(character, sheet)
            .FirstOrDefault(t => resource.IsAuto && t.Key == resource.Key && t.RechargeRoll is not null)?.RechargeRoll
            ?? throw AppException.Validation("resourceId", string.Format(Strings.CharTrackNoRechargeRoll, character.LabelOf(resource)));
        var recharged = character.RollResourceRecharge(resourceId, roll, request.Value, clock.UtcNow);
        return new RechargeRollResultDto(await tracker.SaveAsync(character, cancellationToken), recharged);
    }

    public async Task<CharacterDetailDto> RecordRollsAsync(Guid currentUserId, Guid characterId, Guid resourceId, ResourceRollsRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.RecordResourceRolls(resourceId, request.Values ?? [], clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task DeleteAsync(Guid currentUserId, Guid characterId, Guid resourceId, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.RemoveManualResource(resourceId, clock.UtcNow);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await tracker.NotifyAsync(character, cancellationToken);
    }
}

public sealed class RestHandler(
    Dnd5eCharacterLoader loader,
    CharacterTracker tracker,
    RestRequestLoader restRequests,
    ICampaignNotifier notifier,
    IDiceRoller dice,
    CompanionPlanner companions,
    Entities.EntityRests entityRests,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> ShortRestAsync(Guid currentUserId, Guid characterId, ShortRestRequest? request, CancellationToken cancellationToken = default)
    {
        var character = await LoadForDmAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var hitDice = request?.HitDice?.ToDictionary(d => d.Key, d => d.Value, StringComparer.Ordinal)
            ?? new Dictionary<string, int>(StringComparer.Ordinal);
        await entityRests.EnsureHitDiceAsync(character, hitDice, cancellationToken);
        var repair = request?.EntityHitDice is { } entityDice ? await entityRests.ValidateAsync(character, entityDice, hitDice, cancellationToken) : null;
        var now = clock.UtcNow;
        character.ShortRest(hitDice, sheet, dice, now);
        await entityRests.RepairAsync(character, sheet, repair, now, cancellationToken);
        await entityRests.AfterRestAsync([character], longRest: false, now, cancellationToken);
        return await SaveAsync(currentUserId, character, now, cancellationToken);
    }

    public async Task<CharacterDetailDto> LongRestAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var character = await LoadForDmAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var now = clock.UtcNow;
        character.LongRest(sheet, now, dice);
        await companions.RestoreAfterLongRestAsync([character], now, cancellationToken);
        await entityRests.AfterRestAsync([character], longRest: true, now, cancellationToken);
        return await SaveAsync(currentUserId, character, now, cancellationToken);
    }

    private async Task<Dnd5eCharacter> LoadForDmAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        if (!loaded.IsDm)
        {
            throw AppException.Forbidden(RestRequestErrors.AskTheDm);
        }

        return loaded.Character;
    }

    private async Task<CharacterDetailDto> SaveAsync(Guid currentUserId, Dnd5eCharacter character, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var cancelled = await restRequests.CancelPendingAsync([character.Id], currentUserId, now, cancellationToken);
        var detail = await tracker.SaveAsync(character, cancellationToken);
        await RestRequestLoader.NotifyAsync(notifier, cancelled, now, cancellationToken);
        return detail;
    }
}
