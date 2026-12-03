using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Encounters;

namespace OpenTrpg.Systems.Dnd5e.Application.Encounters;

public sealed partial class EncounterHandler
{
    public async Task<EncounterDto> HitPointsAsync(Guid currentUserId, Guid campaignId, IReadOnlyList<CombatantHitPointsChange> changes, CancellationToken cancellationToken = default)
    {
        var characters = await party.LoadAsync(campaignId, currentUserId, cancellationToken);
        var encounter = await RequireAsync(campaignId, cancellationToken);
        var now = clock.UtcNow;
        var targets = changes.Select(c => (Change: c, Combatant: encounter.Get(c.CombatantId))).ToList();

        var characterById = characters.ToDictionary(c => c.Id);
        var touched = new List<Dnd5eCharacter>();
        foreach (var (_, combatant) in targets.Where(t => t.Combatant.Kind == CombatantKind.Character))
        {
            touched.Add(characterById.GetValueOrDefault(combatant.CharacterId!.Value)
                ?? throw DomainException.RuleViolation(string.Format(Strings.EncounterCombatantInactive, combatant.Name)));
        }

        var sheetsById = await sheets.CalculateManyAsync(touched, cancellationToken);
        var damage = new List<DamageOutcomeDto>();
        var entityDamages = new List<Characters.Entities.EntityDamageOutcomeDto>();

        foreach (var (change, combatant) in targets)
        {
            if (change.SourceCharacterId is { } sourceId && change.HitPointsDelta is < 0 and var dealt)
            {
                var source = characterById.GetValueOrDefault(sourceId)
                    ?? throw AppException.Validation("sourceCharacterId", Strings.EncounterSourceCharacterInvalid);
                await counters.RaiseAsync(source, CounterEventKind.DamageDealt, -dealt, now, cancellationToken, encounter.Round);
                touched.Add(source);
            }

            if (combatant.Kind == CombatantKind.Creature)
            {
                combatant.SetVitals(change.SetHitPointsCurrent, change.SetTemporaryHitPoints, null);
                if (change.GrantTemporaryHitPoints is { } granted)
                {
                    combatant.GrantTemporaryHitPoints(granted);
                }

                switch (change.HitPointsDelta)
                {
                    case < 0 and var taken:
                        combatant.TakeDamage(-taken);
                        break;
                    case > 0 and var healing:
                        combatant.Heal(healing);
                        break;
                }

                continue;
            }

            var character = characterById[combatant.CharacterId!.Value];
            var maxHp = sheetsById[character.Id].HitPointsMax;
            if (change.EntityId is { } entityId)
            {
                if (await entityDamage.ChangeAsync(character, entityId, change.HitPointsDelta, change.SetHitPointsCurrent, change.SetTemporaryHitPoints, now, cancellationToken) is { } outcome)
                {
                    entityDamages.Add(outcome);
                }

                continue;
            }

            var pooled = change.SetHitPointsCurrent is { } pooledHp && await entityDamage.SetPilotHitPointsAsync(character, pooledHp, now, cancellationToken) is not null;
            if ((change.SetHitPointsCurrent is not null && !pooled) || change.SetTemporaryHitPoints is not null)
            {
                character.ApplyCombatUpdate(
                    new CombatUpdate
                    {
                        HitPointsCurrent = change.SetHitPointsCurrent is { } current && !pooled ? Math.Min(current, maxHp) : null,
                        TemporaryHitPoints = change.SetTemporaryHitPoints,
                    },
                    maxHp,
                    now);
            }

            if (change.GrantTemporaryHitPoints is { } temporary && temporary > character.TemporaryHitPoints)
            {
                character.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = temporary }, maxHp, now);
            }

            switch (change.HitPointsDelta)
            {
                case < 0 and var taken:
                    damage.Add(DamageOutcomeDto.From(character.Id, await entityDamage.ApplyToCharacterAsync(character, -taken, now, cancellationToken)));
                    break;
                case > 0 and var healing when !await entityDamage.HealPoolAsync(character, healing, now, cancellationToken):
                    character.Heal(healing, maxHp, now);
                    break;
            }
        }

        encounter.Touch(now);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var character in touched.DistinctBy(c => c.Id))
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        await NotifyAsync(campaignId, now, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken) with { Damage = damage, EntityDamage = entityDamages.Count == 0 ? null : entityDamages };
    }

    private async Task<Dnd5eEncounter> GetOrCreateAsync(Guid campaignId, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var encounter = await encounters.GetAsync(campaignId, cancellationToken);
        if (encounter is null)
        {
            encounter = Dnd5eEncounter.Create(campaignId, now);
            encounters.Add(encounter);
        }

        return encounter;
    }

    private async Task<Dnd5eEncounter> RequireAsync(Guid campaignId, CancellationToken cancellationToken) =>
        await encounters.GetAsync(campaignId, cancellationToken)
        ?? throw DomainException.NotFound(Strings.EncounterNone);

    private async Task<EncounterDto> SaveAsync(Dnd5eEncounter encounter, IReadOnlyList<Dnd5eCharacter> characters, DateTimeOffset now, CancellationToken cancellationToken)
    {
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await NotifyAsync(encounter.CampaignId, now, cancellationToken);
        return await ToDtoAsync(encounter, characters, cancellationToken);
    }

    private Task NotifyAsync(Guid campaignId, DateTimeOffset now, CancellationToken cancellationToken) =>
        notifier.NotifyAsync(new CampaignEvent(Dnd5eEventTypes.EncounterUpdated, campaignId, null, null, now), cancellationToken);

    private async Task<EncounterDto> ToDtoAsync(Dnd5eEncounter? encounter, IReadOnlyList<Dnd5eCharacter> characters, CancellationToken cancellationToken)
    {
        if (encounter is null)
        {
            return new EncounterDto(1, null, [], null);
        }

        var inFight = encounter.Combatants
            .Where(c => c.CharacterId is not null)
            .Select(c => c.CharacterId!.Value)
            .ToHashSet();
        var members = (await sheets.BuildPartyAsync(characters.Where(c => inFight.Contains(c.Id)).ToList(), cancellationToken))
            .ToDictionary(m => m.Id);

        var inside = new Dictionary<Guid, Characters.Entities.CombatantEntityDto>();
        foreach (var character in characters.Where(c => inFight.Contains(c.Id)))
        {
            if (await entityCombatants.ForAsync(character, cancellationToken) is { } occupied)
            {
                inside[character.Id] = occupied;
            }
        }

        var combatants = encounter.InTurnOrder().Select(c =>
        {
            var member = c.CharacterId is { } id ? members.GetValueOrDefault(id) : null;
            var portrait = c.PortraitFileId is { } file ? FileUrls.For(file) : member?.PortraitUrl;
            return member is null
                ? new CombatantDto(c.Id, c.Kind.ToString(), c.CharacterId, c.CreatureIndex, c.Name, c.Initiative, c.InitiativeBonus,
                    c.Attitude.ToString(), c.PortraitFileId, portrait, c.ArmorClass, c.HitPointsMax, c.HitPointsCurrent,
                    c.TemporaryHitPoints, c.IsDown, null)
                : new CombatantDto(c.Id, c.Kind.ToString(), c.CharacterId, c.CreatureIndex, c.Name, c.Initiative, c.InitiativeBonus,
                    c.Attitude.ToString(), c.PortraitFileId, portrait, member.ArmorClass, member.HitPointsMax, member.HitPointsCurrent,
                    member.TemporaryHitPoints, member.HitPointsCurrent == 0, member) { Entity = inside.GetValueOrDefault(member.Id) };
        }).ToList();

        return new EncounterDto(encounter.Round, encounter.ActiveCombatantId, combatants, encounter.UpdatedAt);
    }
}
