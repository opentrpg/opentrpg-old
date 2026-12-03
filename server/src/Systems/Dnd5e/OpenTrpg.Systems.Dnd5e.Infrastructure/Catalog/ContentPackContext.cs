using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed record ContentPackContext(
    IReadOnlyDictionary<string, string> Classes,
    IReadOnlyDictionary<string, string> SrdSubclasses,
    IReadOnlyDictionary<string, string> Skills,
    IReadOnlyDictionary<string, string>? OptionSets = null,
    IReadOnlyDictionary<string, (string SetId, string Source)>? Options = null,
    IReadOnlyDictionary<string, string>? Spells = null,
    IReadOnlySet<string>? SrdItems = null,
    IReadOnlySet<string>? EquipmentCategories = null,
    IReadOnlyDictionary<string, (string ClassIndex, string Source)>? PackSubclasses = null,
    IReadOnlyDictionary<string, string>? Races = null,
    IReadOnlySet<string>? CasterClasses = null,
    IReadOnlySet<string>? CantripOnlyClasses = null,
    IReadOnlyDictionary<string, int>? SpellLevels = null,
    IReadOnlyList<(string Key, string Source)>? ResourceKeys = null,
    IReadOnlyList<(string SetId, string ClassIndex, string Source)>? SetClasses = null,
    IReadOnlyList<(string ClassIndex, int Level, string Key, string Source)>? LevelChoiceKeys = null)
{
    public IReadOnlyDictionary<string, string>? Packs { get; init; }

    public IReadOnlyList<(string Key, string ClassIndex, string Source)> ResourceOwners { get; init; } = [];

    public IReadOnlyDictionary<string, IReadOnlySet<string>>? Vocabularies { get; init; }

    public IReadOnlySet<string>? Conditions { get; init; }

    public IReadOnlySet<string>? PanelStates { get; init; }

    public IReadOnlyDictionary<string, string>? ClassPanels { get; init; }

    public IReadOnlySet<string>? ItemModes { get; init; }

    public IReadOnlySet<string>? CounterKeys { get; init; }

    public IReadOnlySet<string>? PlayerRestoreKeys { get; init; }

    public IReadOnlySet<string>? RollTableKeys { get; init; }

    public IReadOnlySet<string>? Creatures { get; init; }

    public IReadOnlySet<string>? Sounds { get; init; }

    public IReadOnlyDictionary<string, IReadOnlySet<string>>? LinkTargets { get; init; }

    public IReadOnlyDictionary<string, IReadOnlyList<StartingItem>>? ItemContents { get; init; }

    public string? BaseId { get; init; }

    public TranslationTargets? Translations { get; init; }
}
