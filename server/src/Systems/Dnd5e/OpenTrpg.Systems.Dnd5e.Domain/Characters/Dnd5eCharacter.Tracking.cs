namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record TrackingValues(int HitPointsCurrent, int TemporaryHitPoints, IReadOnlyDictionary<Guid, int> ResourcesUsed);

public sealed partial class Dnd5eCharacter
{
    public TrackingValues Tracking => new(HitPointsCurrent, TemporaryHitPoints, _resources.ToDictionary(r => r.Id, r => r.Used));

    public void RestoreTracking(TrackingValues values)
    {
        ArgumentNullException.ThrowIfNull(values);
        HitPointsCurrent = values.HitPointsCurrent;
        TemporaryHitPoints = values.TemporaryHitPoints;
        foreach (var resource in _resources)
        {
            if (values.ResourcesUsed.TryGetValue(resource.Id, out var used))
            {
                resource.SetUsed(used);
            }
        }
    }
}
