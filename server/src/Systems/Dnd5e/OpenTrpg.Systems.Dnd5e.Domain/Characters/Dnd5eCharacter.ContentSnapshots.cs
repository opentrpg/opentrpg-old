namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public string ContentSnapshotsJson { get; private set; } = "[]";

    public IReadOnlyList<ContentSnapshot> ContentSnapshots => ContentSnapshotList.Parse(ContentSnapshotsJson);
}
