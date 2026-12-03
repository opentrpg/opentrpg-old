namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public string ContentSnapshotsJson { get; private set; } = "[]";

    public IReadOnlyList<ContentSnapshot> ContentSnapshots => ContentSnapshotList.Parse(ContentSnapshotsJson);

    public bool AcknowledgeContent(string type, string index)
    {
        var current = ContentSnapshots;
        if (!current.Any(s => s.Matches(type, index)))
        {
            return false;
        }

        ContentSnapshotsJson = ContentSnapshotList.Serialize(ContentSnapshotList.Without(current, type, index));
        return true;
    }
}
