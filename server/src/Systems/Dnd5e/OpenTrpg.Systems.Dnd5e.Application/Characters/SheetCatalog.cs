using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class SheetCatalog
{
    private const int FallbackHitDie = 8;

    private readonly Dictionary<string, ClassDefinition> _classes;
    private readonly Dictionary<string, ClassInfo> _classInfos;
    private readonly Dictionary<string, SubclassDefinition> _subclasses;
    private readonly Dictionary<string, RaceDefinition> _races;
    private readonly Dictionary<string, SubraceDefinition> _subraces;
    private readonly ILookup<string, RaceExtensionDefinition> _raceExtensions;
    private readonly Dictionary<string, string> _grantedSpellNames;
    private readonly Dictionary<string, BackgroundDefinition> _backgrounds;
    private readonly Dictionary<string, SpellDefinition> _spells;
    private readonly Dictionary<string, OptionDefinition> _options;
    private readonly PrerequisiteNames _prerequisiteNames;
    private readonly IReadOnlyList<LevelChoiceRule> _rules;
    private readonly Dictionary<string, SkillDefinition> _skillTexts;
    private readonly IReadOnlyList<SkillInfo> _skills;
    private readonly IReadOnlyList<FeatureDefinition> _featureResources;
    private readonly IReadOnlyList<SubclassLevel> _subclassLevels;
    private readonly IReadOnlyList<TraitDefinition> _traitResources;

    public ContentTexts Texts { get; set; } = ContentTexts.Originals;

    private SheetCatalog(
        IEnumerable<ClassDefinition> classes,
        IReadOnlyList<ClassLevel> levels,
        IEnumerable<SubclassDefinition> subclasses,
        IEnumerable<RaceDefinition> races,
        IEnumerable<SubraceDefinition> subraces,
        IEnumerable<BackgroundDefinition> backgrounds,
        IEnumerable<SpellDefinition> spells,
        IEnumerable<OptionDefinition> options,
        IReadOnlyList<SkillDefinition> skills,
        IEnumerable<RaceExtensionDefinition> raceExtensions,
        IEnumerable<SpellDefinition> grantedSpells,
        IReadOnlyList<FeatureDefinition> featureResources,
        IReadOnlyList<SubclassLevel> subclassLevels,
        IReadOnlyList<TraitDefinition> traitResources,
        PrerequisiteNames prerequisiteNames,
        IReadOnlyList<LevelChoiceRule> rules)
    {
        _classes = classes.ToDictionary(c => c.Index, StringComparer.Ordinal);
        _classInfos = _classes.Values.ToDictionary(c => c.Index, c => ClassInfo.From(c, levels), StringComparer.Ordinal);
        _subclasses = subclasses.ToDictionary(s => s.Index, StringComparer.Ordinal);
        _races = races.ToDictionary(r => r.Index, StringComparer.Ordinal);
        _subraces = subraces.ToDictionary(s => s.Index, StringComparer.Ordinal);
        _backgrounds = backgrounds.ToDictionary(b => b.Index, StringComparer.Ordinal);
        _spells = spells.ToDictionary(s => s.Index, StringComparer.Ordinal);
        _options = options.ToDictionary(o => o.Index, StringComparer.Ordinal);
        _prerequisiteNames = prerequisiteNames;
        _skills = [.. skills.Select(SkillInfo.From)];
        _skillTexts = skills.ToDictionary(s => s.Index, StringComparer.Ordinal);
        _rules = rules;
        _raceExtensions = raceExtensions.ToLookup(e => e.RaceIndex, StringComparer.Ordinal);
        _grantedSpellNames = grantedSpells.GroupBy(s => s.Index, StringComparer.Ordinal).ToDictionary(g => g.Key, g => g.First().Name, StringComparer.Ordinal);
        _featureResources = featureResources;
        _subclassLevels = subclassLevels;
        _traitResources = traitResources;
    }

    public static async Task<SheetCatalog> LoadAsync(
        ICatalogRepository catalog,
        IReadOnlyCollection<Dnd5eCharacter> characters,
        bool includeSpells,
        CancellationToken cancellationToken)
    {
        static List<string> Distinct(IEnumerable<string?> values) =>
            values.OfType<string>().Distinct(StringComparer.Ordinal).ToList();

        var classIndexes = Distinct(characters.SelectMany(c => c.Classes).Select(c => c.ClassIndex));
        var classes = await catalog.ListClassesByIndexAsync(classIndexes, cancellationToken);
        var levels = await catalog.ListClassLevelsByClassAsync(classIndexes, cancellationToken);
        var subclassIndexes = Distinct(characters.SelectMany(c => c.Classes).Select(c => c.SubclassIndex));
        var subclasses = await catalog.ListSubclassesByIndexAsync(subclassIndexes, cancellationToken);
        var featureResources = await catalog.ListFeatureEffectsAsync(classIndexes, subclassIndexes, cancellationToken);
        var subclassLevels = subclassIndexes.Count == 0 ? [] : await catalog.ListSubclassLevelsAsync(subclassIndexes, cancellationToken);
        var raceIndexes = Distinct(characters.Select(c => c.RaceIndex));
        var races = await catalog.ListRacesByIndexAsync(raceIndexes, cancellationToken);
        var subraces = await catalog.ListSubracesByIndexAsync(Distinct(characters.Select(c => c.SubraceIndex)), cancellationToken);
        var raceExtensions = await catalog.ListRaceExtensionsAsync(raceIndexes, cancellationToken);

        var options = await catalog.ListOptionsByIndexAsync(
            Distinct(characters.SelectMany(ChoiceEffects.OptionIndexes).Concat(characters.SelectMany(c => c.ItemEnhancements.Values.SelectMany(v => v)))),
            cancellationToken);
        var prerequisiteNames = await PrerequisiteNames.LoadAsync(catalog, options.Select(o => o.Prerequisites), options, cancellationToken);

        var grantedSpellIndexes = Distinct(races.Select(r => r.Grants)
            .Concat(subraces.Select(s => s.Grants))
            .Concat(raceExtensions.Select(e => e.Grants))
            .Concat(options.Select(o => o.Grants))
            .Concat(subclassLevels.Select(l => l.Grants))
            .SelectMany(g => g.Spells)
            .Where(s => s.Uses is not null)
            .Select(s => s.Index));
        var grantedSpells = await catalog.ListSpellsByIndexAsync(grantedSpellIndexes, cancellationToken);
        var backgrounds = await catalog.ListBackgroundsByIndexAsync(Distinct(characters.Select(c => c.BackgroundIndex)), cancellationToken);
        var spells = includeSpells
            ? await catalog.ListSpellsByIndexAsync(Distinct(characters.SelectMany(c => c.Spells).Select(s => s.SpellIndex)), cancellationToken)
            : [];
        var skills = await catalog.ListSkillsAsync(cancellationToken);
        var rules = new List<LevelChoiceRule>();
        foreach (var classIndex in classIndexes)
        {
            rules.AddRange(await catalog.ListLevelChoiceRulesAsync(classIndex, cancellationToken));
        }


        var traitResources = raceIndexes.Count == 0 ? [] : await catalog.ListTraitResourcesAsync(cancellationToken);

        return new SheetCatalog(classes, levels, subclasses, races, subraces, backgrounds, spells, options, skills, raceExtensions, grantedSpells, featureResources, subclassLevels, traitResources, prerequisiteNames, rules);
    }

    public ClassDefinition? Class(string index) => _classes.GetValueOrDefault(index);

    public SubclassDefinition? Subclass(string? index) => index is null ? null : _subclasses.GetValueOrDefault(index);

    public RaceDefinition? Race(string? index) => index is null ? null : _races.GetValueOrDefault(index);

    public SubraceDefinition? Subrace(string? index) => index is null ? null : _subraces.GetValueOrDefault(index);

    public OptionGrants? RaceGrants(string? raceIndex) =>
        Race(raceIndex) is { } race ? RaceExtensions(race.Index).Aggregate(race.Grants, (grants, extension) => grants.Merge(extension.Grants)) : null;

    public IReadOnlyList<RaceExtensionDefinition> RaceExtensions(string? raceIndex) => raceIndex is null ? [] : [.. _raceExtensions[raceIndex]];

    public BackgroundDefinition? Background(string? index) => index is null ? null : _backgrounds.GetValueOrDefault(index);

    public SpellDefinition? Spell(string index) => _spells.GetValueOrDefault(index);

    public OptionDefinition? Option(string index) => _options.GetValueOrDefault(index);

    public Func<CharacterItem, IReadOnlyList<AppliedEnhancement>> Enhancements(Dnd5eCharacter character) => ItemEnhancementEffects.For(character, Option, o => Texts.Name(o.Source, o.LocalizedJson, o.Name));

    public string? ResourceName(string key) =>
        _featureResources.Select(f => f.Resource).Concat(_traitResources.Select(t => t.Resource)).FirstOrDefault(r => r?.Key == key)?.Name;

    public ItemEnhancementGrant? ItemEnhancement(Dnd5eCharacter character) => ItemEnhancementGrants.Find(character, _featureResources);

    public CompanionGrant? Companion(Dnd5eCharacter character) => CompanionGrants.Find(character, _featureResources);
}
