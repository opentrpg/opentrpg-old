using OpenTrpg.Core.Application.ContentPacks;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Party;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eProgressionSystem(
    Dnd5eCharacterParts parts,
    LevelUpPlanner planner,
    ApplyLevelUpHandler levelUp,
    LevelGrants.LevelGrantLog levelGrants,
    IContentTextSource texts,
    IDateTimeProvider clock) : IProgressionSystem
{
    public async Task<JsonObject> PlanAsync(CharacterRef character, JsonElement? query, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var classIndex = query is { ValueKind: JsonValueKind.Object } q && q.TryGetProperty("classIndex", out var value) && value.ValueKind == JsonValueKind.String
            ? value.GetString()
            : null;
        var plan = await planner.BuildAsync(loaded, classIndex, new HashSet<string>(StringComparer.Ordinal), cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(plan.ToDto(await texts.GetAsync(cancellationToken)));
    }

    public async Task ApplyAsync(CharacterRef character, JsonElement request, bool actorIsDm, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var body = Dnd5eCharacterParts.FromJson<LevelUpRequest>(request)
            ?? throw AppException.Validation("classIndex", Strings.Dnd5eLevelUpInvalid);
        await levelUp.ApplyAsync(loaded, body, clock.UtcNow, cancellationToken);
    }

    public async Task GrantAsync(IReadOnlyList<CharacterRef> characters, Guid grantedBy, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var granted = (await parts.LoadManyAsync(characters, cancellationToken)).Where(c => c.GrantLevelUp(grantedBy, now)).ToList();
        await levelGrants.RecordAsync(granted, grantedBy, now, cancellationToken);
    }

    public async Task RevokeAsync(IReadOnlyList<CharacterRef> characters, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var revoked = (await parts.LoadManyAsync(characters, cancellationToken)).Where(c => c.RevokeLevelUp(now)).ToList();
        await levelGrants.RemoveOpenAsync(revoked, cancellationToken);
    }
}

public sealed class Dnd5eCombatSystem(Dnd5eCharacterParts parts, ICharacterSheetService sheets, Characters.Entities.EntityDamage entityDamage) : ICombatSystem
{
    public async Task<JsonObject> BuildSummaryAsync(CharacterRef character, SystemSheet sheet, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject((await sheets.BuildSystemDetailAsync(loaded, cancellationToken)).Combat);
    }

    public async Task<JsonObject> ApplyDamageAsync(CharacterRef character, int amount, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(DamageOutcomeDto.From(loaded.Id, await entityDamage.ApplyToCharacterAsync(loaded, amount, now, cancellationToken)));
    }

    public async Task HealAsync(CharacterRef character, int amount, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var sheet = await sheets.CalculateAsync(loaded, cancellationToken);
        loaded.Heal(amount, sheet.HitPointsMax, now);
    }

    public async Task SetConditionsAsync(
        CharacterRef character,
        IReadOnlyList<string> add,
        IReadOnlyList<string> remove,
        DateTimeOffset now,
        CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var sheet = await sheets.CalculateAsync(loaded, cancellationToken);
        var removed = remove.Select(i => i.Trim()).ToHashSet(StringComparer.Ordinal);
        var result = loaded.Conditions.Where(c => !removed.Contains(c.Index)).ToList();
        foreach (var index in add.Select(i => i.Trim()).Where(i => i.Length > 0))
        {
            if (!result.Any(c => c.Index == index))
            {
                result.Add(new CharacterCondition(index));
            }
        }

        loaded.ApplyCombatUpdate(new CombatUpdate { Conditions = result }, sheet.HitPointsMax, now);
    }
}

public sealed class Dnd5eChoiceSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    InvalidChoicesPlanner planner,
    InvalidChoicesHandler handler) : IChoiceSystem
{
    public async Task<IReadOnlyList<JsonObject>> FindInvalidAsync(CharacterRef character, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var sheet = await sheets.CalculateAsync(loaded, cancellationToken);
        return (await planner.FindAsync(loaded, sheet, cancellationToken))
            .Select(i => Dnd5eCharacterParts.ToJsonObject(InvalidChoicesPlanner.ToDto(i)))
            .ToList();
    }

    public async Task ReplaceInvalidAsync(CharacterRef character, JsonElement replacements, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var request = Dnd5eCharacterParts.FromJson<ReplaceInvalidChoicesRequest>(replacements)
            ?? throw AppException.Validation("choices", Strings.Dnd5eReplacementsInvalid);
        await handler.ApplyAsync(loaded, request, now, cancellationToken);
    }
}

public sealed class Dnd5ePartySystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    PartyRestHandler rests,
    PartyAdjustHandler adjust) : IPartySystem
{
    public async Task<JsonObject> BuildPartyAsync(IReadOnlyList<CharacterRef> characters, CancellationToken cancellationToken = default) =>
        Dnd5eCharacterParts.ToJsonObject(new PartyDto(await sheets.BuildPartyAsync(await parts.LoadManyAsync(characters, cancellationToken), cancellationToken)));

    public async Task<JsonObject> RestAsync(IReadOnlyList<CharacterRef> characters, string kind, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadManyAsync(characters, cancellationToken);
        await rests.RestAsync(loaded, kind.Trim().ToLowerInvariant(), now, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(new PartyDto(await sheets.BuildPartyAsync(loaded, cancellationToken)));
    }

    public async Task RechargeAsync(IReadOnlyList<CharacterRef> characters, string kind, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var scope = RechargeScopes.For(EnumNames.Parse<RechargeKind>(kind));
        foreach (var character in await parts.LoadManyAsync(characters, cancellationToken))
        {
            character.Recharge(scope, now);
        }
    }

    public async Task<JsonObject> AdjustAsync(IReadOnlyList<CharacterRef> characters, JsonElement adjustments, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadManyAsync(characters, cancellationToken);
        var list = Dnd5eCharacterParts.FromJson<List<PartyAdjustment>>(adjustments)
            ?? throw AppException.Validation("adjustments", Strings.Dnd5eAdjustmentsInvalid);
        var damage = await adjust.ApplyAsync(loaded, list, now, cancellationToken);
        return Dnd5eCharacterParts.ToJsonObject(new PartyDto(await sheets.BuildPartyAsync(loaded, cancellationToken)) { Damage = damage });
    }
}
