using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters.Entities;

public sealed record EntityHitDice(Guid EntityId, Dictionary<string, int> Dice);

public sealed class EntityRests(EntityPlanner planner, EntityNotifier notifier, ICharacterEntityRepository entities, IDiceRoller dice)
{
    public const string PayloadKey = "entityHitDice";

    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public async Task AfterRestAsync(IReadOnlyList<Dnd5eCharacter> characters, bool longRest, DateTimeOffset now, CancellationToken cancellationToken)
    {
        foreach (var entity in await entities.ListByOwnersAsync(characters.Select(c => c.Id).ToList(), cancellationToken))
        {
            if (entity.IsForm)
            {
                await notifier.RemoveFormAsync(entity, cancellationToken);
                continue;
            }

            var owner = characters.First(c => c.Id == entity.CharacterId);
            var rule = await planner.RuleAsync(entity, cancellationToken, owner);
            if (rule is { Slots.Count: > 0 } && EntitySlotValues.WindowOpensOn(rule.ChangeWindow, longRest))
            {
                entity.OpenSlotWindow(now);
            }

            if (longRest && entity.Status != EntityStatus.Lost && rule is { Repairs.LongRest: EntityRule.FullRestore })
            {
                var view = await planner.ViewAsync(entity, owner, cancellationToken);
                entity.RestoreFull(view.HitPointsMax, now);
            }
        }
    }

    public async Task<JsonNode?> ValidateAsync(Dnd5eCharacter character, JsonElement payload, IReadOnlyDictionary<string, int> ownDice, CancellationToken cancellationToken) =>
        Read(payload) is { } request ? JsonSerializer.SerializeToNode(await ValidateAsync(character, request, ownDice, cancellationToken), Json) : null;

    public async Task<EntityHitDice> ValidateAsync(Dnd5eCharacter character, EntityHitDice request, IReadOnlyDictionary<string, int> ownDice, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(request);
        var entity = await entities.GetAsync(request.EntityId, cancellationToken);
        if (entity is null || entity.CharacterId != character.Id || entity.IsForm)
        {
            throw AppException.Validation(PayloadKey, Strings.CharEntityNotFound);
        }

        var rule = await planner.RuleAsync(entity, cancellationToken);
        if (entity.Status == EntityStatus.Lost || rule?.Repairs.ShortRest is null)
        {
            throw AppException.Validation(PayloadKey, string.Format(Strings.CharEntityNoHitDiceRepair, await planner.ShownNameAsync(entity, rule, cancellationToken)));
        }

        foreach (var (classIndex, count) in request.Dice)
        {
            if (count < 0 || count + ownDice.GetValueOrDefault(classIndex) > character.HitDiceRemaining(classIndex))
            {
                throw AppException.Validation(PayloadKey, string.Format(Strings.Dnd5eRestHitDiceShort, await planner.ClassNameAsync(classIndex, cancellationToken)));
            }
        }

        return request with { Dice = request.Dice.Where(d => d.Value > 0).ToDictionary() };
    }

    public Task RepairAsync(Dnd5eCharacter character, CharacterSheet sheet, JsonElement payload, DateTimeOffset now, CancellationToken cancellationToken) =>
        RepairAsync(character, sheet, Read(payload), now, cancellationToken);

    public async Task RepairAsync(Dnd5eCharacter character, CharacterSheet sheet, EntityHitDice? request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        if (request is null || await entities.GetAsync(request.EntityId, cancellationToken) is not { IsForm: false } entity
            || entity.CharacterId != character.Id || entity.Status == EntityStatus.Lost)
        {
            return;
        }

        var view = await planner.ViewAsync(entity, character, cancellationToken, sheet);
        if (view.Rule?.Repairs.ShortRest is not { } repair)
        {
            return;
        }

        var spend = character.ClampHitDiceToRemaining(request.Dice);
        var hitDie = sheet.HitDice.ToDictionary(h => h.ClassIndex, h => h.Die, StringComparer.Ordinal);
        var healing = character.SpendHitDiceOnEntity(
            spend, hitDie, dice, roll => EntityFormulas.Evaluate(repair.PerDie, EntityFormulas.RepairVocabulary, view.Variables with { Die = roll }) ?? roll, now);
        entity.Restore(healing, view.HitPointsMax, now);
    }

    private static EntityHitDice? Read(JsonElement payload)
    {
        if (payload.ValueKind != JsonValueKind.Object || !payload.TryGetProperty(PayloadKey, out var value) || value.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        try
        {
            return value.Deserialize<EntityHitDice>(Json) is { Dice: not null } parsed ? parsed : null;
        }
        catch (JsonException)
        {
            throw AppException.Validation(PayloadKey, Strings.Dnd5eRestHitDiceFormat);
        }
    }

    public async Task EnsureHitDiceAsync(Dnd5eCharacter character, IReadOnlyDictionary<string, int> hitDice, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(hitDice);
        foreach (var (classIndex, count) in hitDice.Where(d => d.Value > 0))
        {
            if (!character.Classes.Any(c => c.ClassIndex == classIndex))
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestClassMissing, await planner.ClassNameAsync(classIndex, cancellationToken)));
            }

            if (count > character.HitDiceRemaining(classIndex))
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestHitDiceShort, await planner.ClassNameAsync(classIndex, cancellationToken)));
            }
        }
    }
}
