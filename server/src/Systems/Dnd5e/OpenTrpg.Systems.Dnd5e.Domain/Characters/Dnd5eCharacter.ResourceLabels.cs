
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public IReadOnlyDictionary<string, string> ResourceLabels { get; set; } = new Dictionary<string, string>(StringComparer.Ordinal);

    public string LabelOf(CharacterResource resource)
    {
        ArgumentNullException.ThrowIfNull(resource);
        return resource.Key is { } key && ResourceLabels.TryGetValue(key, out var label) ? label : resource.Name;
    }
}
