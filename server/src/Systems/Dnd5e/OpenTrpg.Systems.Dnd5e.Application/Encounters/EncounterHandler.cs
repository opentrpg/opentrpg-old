using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

public sealed partial class EncounterHandler(
    Dnd5ePartyLoader party,
    IEncounterRepository encounters,
    ICreatureCatalog creatures,
    IFileRepository files,
    ICharacterSheetService sheets,
    Characters.Entities.EntityDamage entityDamage,
    Characters.Entities.EntityCombatants entityCombatants,
    CounterEvents counters,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<EncounterDto> GetAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken);
    }

    public async Task<EncounterDto> AddAsync(Guid currentUserId, Guid campaignId, AddCombatantRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var now = clock.UtcNow;
        var encounter = await GetOrCreateAsync(campaignId, now, cancellationToken);
        var attitude = request.Attitude is null ? (CombatantAttitude?)null : EnumNames.Parse<CombatantAttitude>(request.Attitude);

        if (request.IsGroup)
        {
            var chosen = request.Party == true
                ? characters.Where(c => c.OwnerUserId is not null).ToList()
                : Dnd5ePartyLoader.Select(characters, request.CharacterIds);
            var missing = chosen.Where(c => encounter.Combatants.All(x => x.CharacterId != c.Id)).ToList();
            var bonuses = await sheets.CalculateManyAsync(missing, cancellationToken);
            foreach (var character in missing)
            {
                var side = character.OwnerUserId is null ? CombatantAttitude.Neutral : CombatantAttitude.Ally;
                encounter.AddCharacter(character.Id, character.Name, bonuses[character.Id].Initiative, side, now);
            }

            await entityCombatants.CloseSlotWindowsAsync([.. missing.Select(c => c.Id)], now, cancellationToken);
        }
        else if (request.CharacterId is { } characterId)
        {
            var character = characters.FirstOrDefault(c => c.Id == characterId) ?? throw CharacterErrors.CharacterNotFound();
            var sheet = (await sheets.CalculateManyAsync([character], cancellationToken))[character.Id];
            var defaultAttitude = character.OwnerUserId is null ? CombatantAttitude.Neutral : CombatantAttitude.Ally;
            var added = encounter.AddCharacter(character.Id, request.Name ?? character.Name, sheet.Initiative, attitude ?? defaultAttitude, now);
            added.SetInitiative(request.Initiative);
            await entityCombatants.CloseSlotWindowsAsync([character.Id], now, cancellationToken);
        }
        else
        {
            var creature = await creatures.FindAsync(request.CreatureIndex!.Trim(), cancellationToken)
                ?? throw AppException.NotFound(Strings.EncounterCreatureNotFound);
            if (creature.CompanionOnly)
            {
                throw AppException.Validation("creatureIndex", Strings.EncounterCreatureCompanionOnly);
            }

            var dexterity = creature.Abilities.GetValueOrDefault("dex", 10);
            var bonus = (int)Math.Floor((dexterity - 10) / 2.0);
            for (var i = 0; i < (request.Count ?? 1); i++)
            {
                var added = encounter.AddCreature(creature.Index, request.Name ?? creature.Name, creature.ArmorClass, creature.HitPoints, bonus, attitude ?? CombatantAttitude.Enemy, now);
                added.SetInitiative(request.Initiative);
            }
        }

        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> UpdateAsync(Guid currentUserId, Guid campaignId, Guid combatantId, UpdateCombatantRequest request, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var combatant = encounter.Get(combatantId);
        var now = clock.UtcNow;

        if (request.Name is { } name)
        {
            combatant.Rename(name);
        }

        if (request.Initiative.IsSet)
        {
            combatant.SetInitiative(request.Initiative.Value);
        }

        if (request.Attitude is { } attitude)
        {
            combatant.SetAttitude(EnumNames.Parse<CombatantAttitude>(attitude));
        }

        if (request.PortraitFileId.IsSet)
        {
            if (request.PortraitFileId.Value is { } fileId)
            {
                var file = await files.GetAsync(fileId, cancellationToken);
                if (file is null || file.CampaignId != campaignId || file.Kind != Core.Domain.Files.FileKind.Portrait)
                {
                    throw AppException.Validation("portraitFileId", Strings.EncounterPortraitInvalid);
                }
            }

            combatant.SetPortrait(request.PortraitFileId.Value);
        }

        encounter.Touch(now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> RemoveAsync(Guid currentUserId, Guid campaignId, Guid combatantId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        encounter.Remove(combatantId, now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }

    public async Task<EncounterDto> EndAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            return await ToDtoAsync(null, characters, cancellationToken);
        }

        var now = clock.UtcNow;
        var fighters = encounter.Combatants.Select(c => c.CharacterId).OfType<Guid>().ToHashSet();
        var recharged = characters.Where(c => fighters.Contains(c.Id) && (c.Recharge(RechargeScopes.Scene, now) > 0 | c.EndStatesOn(PanelKinds.EndsOnEncounter, now) | c.EndStatesOn(PanelKinds.EndsOnTurn, now))).ToList();
        characters.Where(c => fighters.Contains(c.Id)).ToList().ForEach(c => c.ForgetCounterRounds(now));
        encounter.End(now);
        var result = await SaveAsync(encounter, characters, now, cancellationToken);
        foreach (var character in recharged)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return result;
    }

    public async Task<EncounterDto> ClearAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            return await ToDtoAsync(null, characters, cancellationToken);
        }

        var now = clock.UtcNow;
        encounter.Clear(now);
        return await SaveAsync(encounter, characters, now, cancellationToken);
    }
}
