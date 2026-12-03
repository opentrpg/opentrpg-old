using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class GetClassHandler(ICatalogRepository catalog)
{
    public async Task<ClassDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var definition = await catalog.GetClassAsync(index, cancellationToken) ?? throw CatalogErrors.ClassNotFound();
        var levels = await catalog.ListClassLevelsAsync(definition.Index, cancellationToken);
        var subclasses = await catalog.ListSubclassesAsync(definition.Index, cancellationToken);
        var subclassLevels = await catalog.ListSubclassLevelsAsync(subclasses.Select(s => s.Index).ToList(), cancellationToken);
        var features = (await catalog.ListFeaturesByClassAsync(definition.Index, cancellationToken)).ToDictionary(f => f.Index);
        var startingEquipment = definition.StartingEquipment;
        var resolve = await StartingEquipmentResolver.PrepareAsync(catalog, [startingEquipment], cancellationToken);
        var toolProficiencies = await ToolProficiencies.ResolveAsync(catalog, definition.ProficiencyNames, cancellationToken);

        return new ClassDetailDto(
            definition.Index,
            definition.Name,
            definition.HitDie,
            definition.SavingThrows,
            definition.ProficiencyNames,
            definition.SpellcastingAbility,
            definition.IsSpellcaster,
            definition.SpellcastingLevel,
            definition.IsPactCaster,
            definition.SubclassFlavor,
            definition.StartingEquipmentText,
            resolve(startingEquipment),
            CatalogJson.SkillChoices(definition.SkillChoicesJson),
            levels
                .Select(l => new ClassLevelDto(
                    l.Level,
                    l.ProfBonus,
                    l.AbilityScoreBonuses,
                    l.CantripsKnown,
                    l.SpellsKnown,
                    l.SpellSlots,
                    CatalogJson.Object(l.ClassSpecificJson),
                    Features(l.FeatureIndexes, features)))
                .ToList(),
            subclasses
                .Select(s => new SubclassDto(
                    s.Index,
                    s.Name,
                    s.Flavor,
                    s.Description,
                    subclassLevels
                        .Where(l => l.SubclassIndex == s.Index)
                        .OrderBy(l => l.Level)
                        .Select(l => new SubclassLevelDto(l.Level, Features(l.FeatureIndexes, features)))
                        .ToList(),
                    s.Source)
                {
                    PrerequisitesText = s.PrerequisitesText ?? PrerequisiteEvaluator.Text(s.Prerequisites, index => index == definition.Index ? definition.Name : index, definition.Index),
                    LocalizedNames = CatalogLocalizedNames.Parse(s.LocalizedNamesJson),
                    Panel = s.Panel,
                    Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
                })
                .ToList())
        {
            Source = definition.Source,
            LocalizedNames = CatalogLocalizedNames.Parse(definition.LocalizedNamesJson),
            ToolProficiencies = toolProficiencies,
            Description = definition.Description,
            SubclassLevel = definition.SubclassLevel,
            HasLevelOneChoices = (await catalog.ListLevelChoiceRulesAsync(definition.Index, cancellationToken)).Any(Characters.LevelUpPlanner.IsInitialClassRule),
            Spellcasting = definition.Spellcasting is { } spellcasting ? ClassSpellcastingDto.From(spellcasting) : null,
            Multiclassing = definition.Multiclassing is { } multiclassing ? ClassMulticlassingDto.From(multiclassing) : null,
            Panel = definition.Panel,
            Resources = definition.Resources.Select(ClassResourceDto.From).ToList(),
            Auxiliary = definition.IsAuxiliary,
            PrerequisitesText = definition.IsAuxiliary
                ? definition.PrerequisitesText ?? PrerequisiteEvaluator.Text(definition.Prerequisites, index => index, null)
                : null,
            CountsAsCasterLevel = definition.CountsAsCasterLevel,
            Provenance = CatalogProvenance.Parse(definition.ProvenanceJson),
        };
    }

    private static List<FeatureDto> Features(IEnumerable<string> indexes, IReadOnlyDictionary<string, FeatureDefinition> features) =>
        indexes.Select(i => features.GetValueOrDefault(i)).OfType<FeatureDefinition>().Select(FeatureDto.From).ToList();
}
