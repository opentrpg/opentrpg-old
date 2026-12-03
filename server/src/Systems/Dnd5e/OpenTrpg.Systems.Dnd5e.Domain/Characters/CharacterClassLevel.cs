using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterClassLevel
{
    private CharacterClassLevel()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CharacterId { get; private set; }

    public string ClassIndex { get; private set; } = string.Empty;

    public string? SubclassIndex { get; private set; }

    public int Level { get; private set; }

    public int Order { get; private set; }

    internal static CharacterClassLevel Create(Guid characterId, ClassEntry entry, int order) => new()
    {
        CharacterId = characterId,
        ClassIndex = entry.ClassIndex,
        SubclassIndex = entry.SubclassIndex,
        Level = entry.Level,
        Order = order,
    };

    internal void Update(ClassEntry entry, int order)
    {
        SubclassIndex = entry.SubclassIndex;
        Level = entry.Level;
        Order = order;
    }
}
