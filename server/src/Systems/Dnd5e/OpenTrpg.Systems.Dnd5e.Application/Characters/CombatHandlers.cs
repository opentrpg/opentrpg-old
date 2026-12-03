using OpenTrpg.Core.Application.ContentPacks;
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

public sealed class CharacterTracker(
    Dnd5eCharacterLoader loader,
    ICharacterSheetService sheets,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock,
    IContentTextSource texts)
{
    public async Task<Dnd5eCharacter> LoadAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken) =>
        (await LoadWithRoleAsync(currentUserId, characterId, cancellationToken)).Character;

    public async Task<LoadedDnd5eCharacter> LoadWithRoleAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        loaded.Character.EnsureCanTrack(currentUserId, loaded.IsDm);
        return loaded;
    }

    public async Task<CharacterSheet> SheetAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        await LabelResourcesAsync(character, sheet, cancellationToken);
        return sheet;
    }

    public Task<OpenTrpg.Core.Domain.Catalog.ContentTexts> TextsAsync(CancellationToken cancellationToken) => texts.GetAsync(cancellationToken);

    public async Task LabelResourcesAsync(Dnd5eCharacter character, CharacterSheet sheet, CancellationToken cancellationToken)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        character.ResourceLabels = CharacterSheetService.AutoResourceTemplates(character, sheet)
            .Where(t => t.Localized is not null)
            .GroupBy(t => t.Key, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => resolved.For(g.First().TextSource, g.First().Localized).Text("name", g.First().Name), StringComparer.Ordinal);
    }

    public async Task<CharacterDetailDto> SaveAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await NotifyAsync(character, cancellationToken);
        return await sheets.BuildDetailAsync(character, cancellationToken);
    }

    public Task NotifyAsync(Dnd5eCharacter character, CancellationToken cancellationToken) =>
        notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, clock.UtcNow, cancellationToken);
}

public sealed class UpdateCombatHandler(
    CharacterTracker tracker,
    ICatalogRepository catalog,
    Campaigns.CampaignPointLimitsReader limits,
    Entities.EntityDamage entityDamage,
    IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, CombatUpdateRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await tracker.LoadWithRoleAsync(currentUserId, characterId, cancellationToken);
        var character = loaded.Character;
        if (!loaded.IsDm)
        {
            if (request.InspirationPoints > character.InspirationPoints)
            {
                throw AppException.Forbidden(Strings.CharTrackInspirationDmOnly);
            }
        }

        var campaignLimits = await limits.ForCampaignAsync(character.CampaignId, cancellationToken);
        if (request.InspirationPoints > campaignLimits.InspirationMax)
        {
            throw AppException.Validation("inspirationPoints", string.Format(Strings.CharTrackInspirationAboveMax, campaignLimits.InspirationMax));
        }

        var spellIndex = string.IsNullOrWhiteSpace(request.ConcentratingOnSpellIndex) ? null : request.ConcentratingOnSpellIndex.Trim();
        if (spellIndex is not null && await catalog.GetSpellAsync(spellIndex, cancellationToken) is null)
        {
            throw AppException.Validation("concentratingOnSpellIndex", string.Format(Strings.CharSpellNotInCatalog, spellIndex));
        }

        var sheet = await tracker.SheetAsync(character, cancellationToken);
        var entity = request.HitPointsCurrent is { } current
            ? await entityDamage.SetPilotHitPointsAsync(character, current, clock.UtcNow, cancellationToken)
            : null;
        character.ApplyCombatUpdate(
            new CombatUpdate
            {
                HitPointsCurrent = entity is null ? request.HitPointsCurrent : null,
                TemporaryHitPoints = request.TemporaryHitPoints,
                DeathSaveSuccesses = request.DeathSaveSuccesses,
                DeathSaveFailures = request.DeathSaveFailures,
                ExhaustionLevel = request.ExhaustionLevel,
                Conditions = request.Conditions?.Select(c => new CharacterCondition(c.Index, c.Note)).ToList(),
                Inspiration = request.Inspiration,
                InspirationPoints = request.InspirationPoints,
                ConcentratingOnSpellIndex = spellIndex,
            },
            sheet.HitPointsMax,
            clock.UtcNow,
            sheet.DeathSaveFailuresToDie);
        var detail = await tracker.SaveAsync(character, cancellationToken);
        if (entity is not null)
        {
            await entityDamage.NotifyAsync(entity, character.Id, cancellationToken);
        }

        return detail;
    }
}

public sealed class ApplyDamageHandler(CharacterTracker tracker, Entities.EntityDamage entityDamage, IDateTimeProvider clock)
{
    public async Task<DamageResultDto> HandleAsync(Guid currentUserId, Guid characterId, DamageRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var result = await entityDamage.ApplyToCharacterAsync(character, request.Amount, clock.UtcNow, cancellationToken);
        var detail = await tracker.SaveAsync(character, cancellationToken);
        return new DamageResultDto(detail, DamageOutcomeDto.From(character.Id, result));
    }
}

public sealed class SetConcentrationHandler(CharacterTracker tracker, ICatalogRepository catalog, IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> HandleAsync(Guid currentUserId, Guid characterId, ConcentrationRequest request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var spellIndex = string.IsNullOrWhiteSpace(request.SpellIndex) ? null : request.SpellIndex.Trim();
        if (spellIndex is not null && await catalog.GetSpellAsync(spellIndex, cancellationToken) is null)
        {
            throw AppException.Validation("spellIndex", string.Format(Strings.CharSpellNotInCatalog, spellIndex));
        }

        character.SetConcentration(spellIndex, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }
}

public sealed class SpellSlotHandler(CharacterTracker tracker, IDateTimeProvider clock)
{
    public async Task<CharacterDetailDto> SpendAsync(Guid currentUserId, Guid characterId, int level, AmountRequest? request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        var sheet = await tracker.SheetAsync(character, cancellationToken);
        character.SpendSpellSlot(level, request?.Amount ?? 1, sheet.SpellSlotMax(level), clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }

    public async Task<CharacterDetailDto> RestoreAsync(Guid currentUserId, Guid characterId, int level, AmountRequest? request, CancellationToken cancellationToken = default)
    {
        var character = await tracker.LoadAsync(currentUserId, characterId, cancellationToken);
        character.RestoreSpellSlot(level, request?.Amount ?? 1, clock.UtcNow);
        return await tracker.SaveAsync(character, cancellationToken);
    }
}
