using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Party;

public sealed class PartyAdjustHandler(
    Dnd5ePartyLoader loader,
    ICharacterSheetService sheets,
    Characters.Entities.EntityDamage entityDamage,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<PartyDto> HandleAsync(Guid currentUserId, Guid campaignId, IReadOnlyList<PartyAdjustment> adjustments, CancellationToken cancellationToken = default)
    {
        var party = await loader.LoadAsync(campaignId, currentUserId, cancellationToken);
        var targets = Dnd5ePartyLoader.Select(party, adjustments.Select(a => a.CharacterId).ToList());
        var now = clock.UtcNow;
        var damage = await ApplyAsync(targets, adjustments, now, cancellationToken);

        await unitOfWork.SaveChangesAsync(cancellationToken);
        foreach (var character in targets)
        {
            await notifier.CharacterUpdatedAsync(campaignId, character.Id, now, cancellationToken);
        }

        return new PartyDto(await sheets.BuildPartyAsync(party, cancellationToken)) { Damage = damage };
    }

    public async Task<List<DamageOutcomeDto>> ApplyAsync(
        IReadOnlyList<Dnd5eCharacter> targets,
        IReadOnlyList<PartyAdjustment> adjustments,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        var sheetsById = (await sheets.CalculateManyAsync(targets, cancellationToken)).ToDictionary();
        var byId = targets.ToDictionary(c => c.Id);
        var damage = new List<DamageOutcomeDto>();

        foreach (var adjustment in adjustments)
        {
            var character = byId[adjustment.CharacterId];
            if (adjustment.HitPointsMax is { } hitPointsMax)
            {
                character.ApplySheetEdit(new SheetEdit { Overrides = WithHitPointsMax(character, hitPointsMax) }, now);
                sheetsById[character.Id] = await sheets.RecalculateAsync(character, cancellationToken);
            }

            var maxHp = sheetsById[character.Id].HitPointsMax;
            if (adjustment.TemporaryHitPoints is { } temporary)
            {
                character.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = temporary }, maxHp, now);
            }

            switch (adjustment.HitPointsDelta)
            {
                case < 0 and var taken:
                    damage.Add(DamageOutcomeDto.From(character.Id, await entityDamage.ApplyToCharacterAsync(character, -taken, now, cancellationToken)));
                    break;
                case > 0 and var healing:
                    character.Heal(healing, maxHp, now);
                    break;
            }

            if (adjustment.AddConditions is { Count: > 0 } || adjustment.RemoveConditions is { Count: > 0 })
            {
                character.ApplyCombatUpdate(new CombatUpdate { Conditions = MergeConditions(character, adjustment) }, maxHp, now);
            }
        }

        return damage;
    }

    private static List<OverrideEntry> WithHitPointsMax(Dnd5eCharacter character, int value)
    {
        var current = character.Overrides.FirstOrDefault(o => o.Field == OverrideFields.HitPointsMax);
        var overrides = character.Overrides
            .Where(o => o.Field != OverrideFields.HitPointsMax)
            .Select(o => new OverrideEntry(o.Field, o.Value, o.Note))
            .ToList();
        if (value > 0)
        {
            overrides.Add(new OverrideEntry(OverrideFields.HitPointsMax, value, current?.Note));
        }

        return overrides;
    }

    private static List<CharacterCondition> MergeConditions(Dnd5eCharacter character, PartyAdjustment adjustment)
    {
        var removed = (adjustment.RemoveConditions ?? []).Select(i => i.Trim()).ToHashSet(StringComparer.Ordinal);
        var result = character.Conditions.Where(c => !removed.Contains(c.Index)).ToList();
        foreach (var added in adjustment.AddConditions ?? [])
        {
            var index = added.Index.Trim();
            if (!result.Any(c => c.Index == index))
            {
                result.Add(new CharacterCondition(index, added.Note));
            }
        }

        return result;
    }
}
