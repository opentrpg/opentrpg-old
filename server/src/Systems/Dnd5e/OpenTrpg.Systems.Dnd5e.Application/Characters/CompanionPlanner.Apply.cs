using System.Globalization;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner
{
    public async Task<CharacterCompanion> ApplyAsync(
        Dnd5eCharacter character,
        string beastIndex,
        string name,
        DateTimeOffset now,
        CancellationToken cancellationToken,
        Guid? companionId = null,
        bool add = false)
    {
        var grant = await GrantAsync(character, cancellationToken) ?? throw NoCompanionFeature();
        var beast = await RequireBeastAsync(grant.Rule, beastIndex, cancellationToken);
        var context = await ContextAsync(character, grant, cancellationToken);
        var all = await companions.ListByCharacterAsync(character.Id, cancellationToken);
        var existing = add ? null
            : companionId is { } id ? all.FirstOrDefault(c => c.Id == id) ?? throw NoCompanion()
            : all.FirstOrDefault();
        await EnsureRoomAsync(grant, character, all.Where(c => c != existing).ToList(), beast, cancellationToken);
        if (existing is null)
        {
            var created = CharacterCompanion.Create(character.Id, beast.Index, name, MaxHitPoints(beast, grant, null, context), now);
            companions.Add(created);
            return created;
        }

        if (string.Equals(existing.BeastIndex, beast.Index, StringComparison.Ordinal))
        {
            existing.Rename(name, now);
        }
        else
        {
            existing.ChangeBeast(beast.Index, name, MaxHitPoints(beast, grant, existing.HitPointsMaxOverride, context), now);
        }

        return existing;
    }

    private async Task EnsureRoomAsync(CompanionGrant grant, Dnd5eCharacter character, IReadOnlyList<CharacterCompanion> others, BeastDto beast, CancellationToken cancellationToken)
    {
        var max = grant.Rule.MaxCountFor(Domain.Rules.AbilityRules.ProficiencyBonus(character.TotalLevel));
        if (others.Count >= max)
        {
            throw AppException.Conflict(max == 1 ? Strings.CharCompanionAlreadyHasOne : string.Format(Strings.CharCompanionAlreadyHasMax, max));
        }

        if (grant.Rule.ChallengeBudgetAt(grant.ClassLevel) is { } budget)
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
                    string.Format(Strings.CharCompanionBudgetExceeded, BeastDto.FormatChallengeRating(total), BeastDto.FormatChallengeRating(budget)));
            }
        }
    }

    public Task ApplyApprovedAsync(Dnd5eCharacter character, string payloadJson, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var payload = CompanionPayload.Parse(payloadJson)
            ?? throw AppException.Validation("payload", Strings.CharCompanionPayloadInvalid);
        return ApplyAsync(character, payload.BeastIndex, payload.Name, now, cancellationToken, payload.CompanionId);
    }

    public async Task RestoreAfterLongRestAsync(IReadOnlyList<Dnd5eCharacter> characters, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var list = await companions.ListByCharactersAsync(characters.Select(c => c.Id).ToList(), cancellationToken);
        foreach (var companion in list)
        {
            var character = characters.First(c => c.Id == companion.CharacterId);
            var grant = await GrantAsync(character, cancellationToken);
            companion.RestoreHitPoints(await MaxHitPointsAsync(companion, grant, await ContextAsync(character, grant, cancellationToken), cancellationToken), now);
        }
    }
}
