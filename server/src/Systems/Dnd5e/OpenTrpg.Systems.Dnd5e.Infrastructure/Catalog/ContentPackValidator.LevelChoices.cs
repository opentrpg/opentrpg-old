using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public static readonly IReadOnlyList<string> FilterSources = [ChoiceFilter.ListSource, ChoiceFilter.SpellbookSource, ChoiceFilter.KnownSource];

    private readonly List<(string Path, string SetId)> _setReferences = [];

    private readonly List<(string Path, string? SetId, string Index)> _optionReferences = [];

    private readonly List<(string Path, string Index)> _spellReferences = [];

    private readonly List<(string Path, string Index)> _raceReferences = [];

    private readonly List<(string Path, string Index)> _classReferences = [];

    private readonly List<(string Path, string Index)> _subclassReferences = [];

    private readonly HashSet<string> _declaredSets = new(StringComparer.Ordinal);

    private bool IsOtherSource(string source) => source != _id;

    private void OptionSet(string path, PackOptionSetJson set, ContentPackRows rows)
    {
        var setId = set.SetId?.Trim();
        if (string.IsNullOrEmpty(setId))
        {
            AddError($"{path}.setId", Strings.PackRequiredField);
            return;
        }

        var existing = _context.OptionSets is { } sets && sets.TryGetValue(setId, out var source) && IsOtherSource(source);
        if (existing)
        {
            if (!_declaredSets.Add(setId))
            {
                AddError($"{path}.setId", string.Format(Strings.PackOptionSetDuplicate, setId));
            }
        }
        else
        {
            var id = Index($"{path}.setId", "optionSets", setId);
            var name = RequiredText($"{path}.name", set.Name, NameMaxLength);
            if (id is null)
            {
                return;
            }

            _declaredSets.Add(id);
            rows.OptionSets.Add(new OptionSetDefinition { SetId = id, Name = name, LocalizedJson = Localized(path, set, set.Localized), ProvenanceJson = Provenance(path, set.Provenance), Source = _id });
        }

        ForEach($"{path}.options", set.Options, (optionPath, option) => Option(optionPath, option, setId, rows));
    }

    private void Option(string path, PackOptionJson option, string setId, ContentPackRows rows, string? category = null, bool creationOnly = false, bool starter = false, bool repeatable = false)
    {
        var index = Index($"{path}.index", "options", option.Index);
        var name = RequiredText($"{path}.name", option.Name, NameMaxLength);
        var definition = new OptionDefinition
        {
            Index = index ?? string.Empty,
            SetId = setId,
            Name = name,
            LocalizedJson = Localized(path, option, option.Localized),
            Description = Paragraphs($"{path}.description", option.Description),
            Trigger = Trigger($"{path}.trigger", option.Trigger),
            Sound = SoundReference($"{path}.sound", option.Sound),
            PrerequisitesText = PrerequisitesText($"{path}.prerequisitesText", option.PrerequisitesText, LevelChoiceRule.NoteMaxLength),
            PrerequisitesJson = Prerequisites($"{path}.prerequisites", option.Prerequisites),
            ModifiersJson = ChoiceModifiers($"{path}.modifiers", option.Modifiers),
            TriggersJson = Triggers($"{path}.triggers", option.Triggers),
            CountersJson = Counters(path, option.Counters, option.CounterSources, option.CounterActions),
            AbilityIncreaseJson = AbilityIncreaseOf($"{path}.abilityIncrease", option.AbilityIncrease),
            GrantsJson = option.Grants is null ? null : Grants($"{path}.grants", option.Grants),
            ResourceJson = option.Resource is null && option.EntityUpgrade?.Resource is { } upgradeResource
                ? Resource($"{path}.entityUpgrade.resource", upgradeResource)
                : Resource($"{path}.resource", option.Resource),
            CostJson = Cost($"{path}.cost", option.Cost, setId),
            ChoicesJson = OptionChoices($"{path}.choices", option.Choices, index, atLevels: false, option.AbilityIncrease is not null),
            LevelChoicesJson = OptionChoices($"{path}.levelChoices", option.LevelChoices, index, atLevels: true, option.AbilityIncrease is not null),
            Parent = ParentOf($"{path}.parent", option.Parent, index),
            Category = category,
            CreationOnly = creationOnly,
            Starter = starter,
            Repeatable = repeatable,
            ItemEffectsJson = ItemEffectsOf($"{path}.itemEffects", option.ItemEffects),
            EntityJson = Entity($"{path}.entity", option.Entity, name),
            EntityUpgradeJson = EntityUpgrade($"{path}.entityUpgrade", option.EntityUpgrade, setId, option.Resource is not null),
            ProvenanceJson = Provenance(path, option.Provenance),
            Source = _id,
        };

        if (index is not null)
        {
            rows.Options.Add(definition);
        }
    }

    private string? Prerequisites(string path, PackPrerequisitesJson? prerequisites) =>
        prerequisites is null ? null : LevelChoiceJson.Serialize(PrerequisitesObject(path, prerequisites, nested: false));
}
