using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eRestSystem(
    Dnd5eCharacterParts parts,
    ICharacterSheetService sheets,
    CompanionPlanner companions,
    RestReplacements replacements,
    Characters.Entities.EntityRests entityRests,
    Characters.Entities.EntityPlanner entityPlanner,
    IDiceRoller dice) : IRestSystem
{
    public const int MaxClasses = 20;

    public IReadOnlyList<string> Kinds { get; } = [Dnd5eRestPayload.KindName(RestKind.Short), Dnd5eRestPayload.KindName(RestKind.Long)];

    public async Task<JsonObject> ValidateRequestAsync(CharacterRef character, string kind, JsonElement payload, CancellationToken cancellationToken = default)
    {
        var restKind = Parse(kind);
        var requested = ReadHitDice(payload);
        if (requested is not null)
        {
            if (requested.Count > MaxClasses)
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestClassCount, MaxClasses));
            }

            if (!requested.All(e => !string.IsNullOrWhiteSpace(e.Key) && e.Value is >= 0 and <= Dnd5eRestPayload.MaxHitDicePerClass))
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestHitDiceRange, Dnd5eRestPayload.MaxHitDicePerClass));
            }

            if (restKind == RestKind.Long && requested.Values.Any(v => v != 0))
            {
                throw AppException.Validation("hitDice", Strings.Dnd5eRestLongNoHitDice);
            }
        }

        var loaded = await parts.LoadAsync(character, cancellationToken);
        var hitDice = restKind == RestKind.Short ? requested ?? [] : new Dictionary<string, int>();
        foreach (var (classIndex, count) in hitDice)
        {
            var index = classIndex.Trim();
            if (count > 0 && !loaded.Classes.Any(c => c.ClassIndex == index))
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestClassMissing, await entityPlanner.ClassNameAsync(index, cancellationToken)));
            }

            if (count > loaded.HitDiceRemaining(index))
            {
                throw AppException.Validation("hitDice", string.Format(Strings.Dnd5eRestHitDiceShort, await entityPlanner.ClassNameAsync(index, cancellationToken)));
            }
        }

        var resolved = await replacements.ResolveAsync(loaded, restKind, RestReplacements.Read(payload) ?? [], cancellationToken);
        var normalized = Dnd5eRestPayload.Normalize(restKind, hitDice);
        var result = JsonNode.Parse(Dnd5eRestPayload.Serialize(normalized, RestReplacements.ToPayload(resolved))) as JsonObject ?? [];
        if (restKind == RestKind.Short && await entityRests.ValidateAsync(loaded, payload, normalized, cancellationToken) is { } entityHitDice)
        {
            result[Characters.Entities.EntityRests.PayloadKey] = entityHitDice;
        }

        return result;
    }

    public async Task ApplyAsync(CharacterRef character, string kind, JsonElement payload, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        var loaded = await parts.LoadAsync(character, cancellationToken);
        var restKind = Parse(kind);
        if (Dnd5eRestPayload.Replacements(payload) is { Count: > 0 } chosen)
        {
            await replacements.ApplyAsync(loaded, restKind, chosen, now, cancellationToken);
        }

        var sheet = await sheets.CalculateAsync(loaded, cancellationToken);
        if (restKind == RestKind.Short)
        {
            loaded.ShortRest(loaded.ClampHitDiceToRemaining(ReadHitDice(payload) ?? []), sheet, dice, now);
            await entityRests.RepairAsync(loaded, sheet, payload, now, cancellationToken);
            await entityRests.AfterRestAsync([loaded], longRest: false, now, cancellationToken);
        }
        else
        {
            loaded.LongRest(sheet, now, dice);
            await companions.RestoreAfterLongRestAsync([loaded], now, cancellationToken);
            await entityRests.AfterRestAsync([loaded], longRest: true, now, cancellationToken);
        }
    }

    private static RestKind Parse(string kind) =>
        Enum.TryParse<RestKind>(kind, ignoreCase: true, out var parsed) && Enum.IsDefined(parsed)
            ? parsed
            : throw AppException.Validation("kind", Strings.PartyRestKindInvalid);

    private static Dictionary<string, int>? ReadHitDice(JsonElement payload)
    {
        if (payload.ValueKind != JsonValueKind.Object || !payload.TryGetProperty("hitDice", out var hitDice) || hitDice.ValueKind == JsonValueKind.Null)
        {
            return null;
        }

        try
        {
            return hitDice.Deserialize<Dictionary<string, int>>();
        }
        catch (JsonException)
        {
            throw AppException.Validation("hitDice", Strings.Dnd5eRestHitDiceFormat);
        }
    }
}
