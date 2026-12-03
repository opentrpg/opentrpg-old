using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Realtime;

public sealed record ResourceUseDelta(Guid Id, string? Key, int Used);

public sealed record TrackingDelta(int Version, int Base)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public DateTimeOffset? UpdatedAt { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? HitPointsCurrent { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public int? TemporaryHitPoints { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public IReadOnlyList<ResourceUseDelta>? Resources { get; init; }

    public static TrackingDelta Between(TrackingChange change)
    {
        ArgumentNullException.ThrowIfNull(change);
        var character = change.Character;
        var before = change.Before;
        var resources = character.Resources
            .Where(r => before.ResourcesUsed.TryGetValue(r.Id, out var used) && used != r.Used)
            .Select(r => new ResourceUseDelta(r.Id, r.Key, r.Used))
            .ToList();
        return new TrackingDelta(character.Character.Version, change.BaseVersion)
        {
            UpdatedAt = character.Character.UpdatedAt,
            HitPointsCurrent = before.HitPointsCurrent == character.HitPointsCurrent ? null : character.HitPointsCurrent,
            TemporaryHitPoints = before.TemporaryHitPoints == character.TemporaryHitPoints ? null : character.TemporaryHitPoints,
            Resources = resources.Count == 0 ? null : resources,
        };
    }

    public JsonObject Full() => Dnd5eCharacterParts.ToJsonObject(this);

    public JsonObject Shared() => new() { ["version"] = Version, ["base"] = Base };
}
