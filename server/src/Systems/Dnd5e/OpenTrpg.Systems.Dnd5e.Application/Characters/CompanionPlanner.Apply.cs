using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CompanionSelection(string BeastIndex, string Name, string? Ability = null, string? Archetype = null, int? HitDiceRolled = null);

public sealed partial class CompanionPlanner
{
    public async Task<CharacterCompanion> ApplyAsync(
        Dnd5eCharacter character,
        CompanionSelection selection,
        DateTimeOffset now,
        CancellationToken cancellationToken,
        Guid? companionId = null,
        bool add = false)
    {
        var grant = await GrantAsync(character, cancellationToken) ?? throw NoCompanionFeature();
        var beast = await RequireBeastAsync(grant.Rule, selection.BeastIndex, cancellationToken);
        var (ability, archetype) = RequireChoices(grant.Rule, selection.Ability, selection.Archetype);
        var owner = await OwnerAsync(character, grant, cancellationToken);
        var all = await companions.ListByCharacterAsync(character.Id, cancellationToken);
        var existing = add ? null
            : companionId is { } id ? all.FirstOrDefault(c => c.Id == id) ?? throw NoCompanion()
            : all.FirstOrDefault();
        await EnsureRoomAsync(grant, owner, all.Where(c => c != existing).ToList(), beast, cancellationToken);
        var companion = existing ?? CharacterCompanion.Create(character.Id, beast.Index, selection.Name, now);
        var changed = existing is null || !string.Equals(existing.BeastIndex, beast.Index, StringComparison.Ordinal);
        if (existing is null)
        {
            companions.Add(companion);
        }
        else if (changed)
        {
            existing.ChangeBeast(beast.Index, selection.Name, now);
        }
        else
        {
            existing.Rename(selection.Name, now);
        }

        companion.Choose(ability, archetype, now);
        if (selection.HitDiceRolled is { } rolled && owner.Roll)
        {
            var dice = Calculate(beast, companion, owner).HitDice;
            if (dice is null || rolled < dice.Count || rolled > dice.Max)
            {
                throw AppException.Validation("hitDiceRolled", string.Format(Strings.CharCompanionHitDiceRange, dice?.Count ?? 0, dice?.Max ?? 0));
            }

            companion.RecordHitDice(rolled, dice.Count, now);
        }

        var max = Calculate(beast, companion, owner).HitPointsMax.Total;
        if (changed)
        {
            companion.RestoreHitPoints(max, now);
        }

        return companion;
    }

    public static (string? Ability, string? Archetype) RequireChoices(CompanionRule rule, string? ability, string? archetype)
    {
        string? chosenAbility = null;
        if (rule.AbilityChoice is { } choice)
        {
            chosenAbility = ability?.Trim().ToLowerInvariant();
            if (chosenAbility is null || !choice.From.Contains(chosenAbility, StringComparer.Ordinal))
            {
                throw AppException.Validation("ability", string.Format(Strings.CharCompanionAbilityInvalid, string.Join(", ", choice.From)));
            }
        }

        if (rule.Growth.Archetypes.Count == 0)
        {
            return (chosenAbility, null);
        }

        var key = archetype?.Trim();
        return rule.Archetype(key) is { } found
            ? (chosenAbility, found.Key)
            : throw AppException.Validation("archetype", string.Format(Strings.CharCompanionArchetypeInvalid, string.Join(", ", rule.Growth.Archetypes.Select(a => a.Key))));
    }

    private async Task EnsureRoomAsync(CompanionGrant grant, CompanionOwner owner, IReadOnlyList<CharacterCompanion> others, CreatureDto beast, CancellationToken cancellationToken)
    {
        var max = grant.Rule.MaxCountAt(owner.Group);
        if (others.Count >= max)
        {
            throw AppException.Conflict(max == 1 ? Strings.CharCompanionAlreadyHasOne : string.Format(Strings.CharCompanionAlreadyHasMax, max));
        }

        if (grant.Rule.ChallengeBudgetAt(owner.Group) is { } budget)
        {
            var total = beast.ChallengeRating;
            foreach (var other in others)
            {
                total += (await BeastAsync(other.BeastIndex, cancellationToken))?.ChallengeRating ?? 0;
            }

            if (total > budget + 1e-9)
            {
                throw AppException.Validation(
                    "beastIndex",
                    string.Format(Strings.CharCompanionBudgetExceeded, CreatureDto.FormatChallengeRating(total), CreatureDto.FormatChallengeRating(budget)));
            }
        }
    }

    public Task ApplyApprovedAsync(Dnd5eCharacter character, string payloadJson, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var payload = CompanionPayload.Parse(payloadJson)
            ?? throw AppException.Validation("payload", Strings.CharCompanionPayloadInvalid);
        return ApplyAsync(character, payload.ToSelection(), now, cancellationToken, payload.CompanionId);
    }

    public async Task RestoreAfterLongRestAsync(IReadOnlyList<Dnd5eCharacter> characters, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var list = await companions.ListByCharactersAsync(characters.Select(c => c.Id).ToList(), cancellationToken);
        foreach (var group in list.GroupBy(c => c.CharacterId))
        {
            var character = characters.First(c => c.Id == group.Key);
            var owner = await OwnerAsync(character, await GrantAsync(character, cancellationToken), cancellationToken);
            foreach (var companion in group)
            {
                companion.RestoreHitPoints(await MaxHitPointsAsync(companion, owner, cancellationToken), now);
            }
        }
    }
}
