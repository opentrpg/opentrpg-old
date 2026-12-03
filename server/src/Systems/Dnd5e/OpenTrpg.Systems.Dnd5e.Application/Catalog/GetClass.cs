using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class GetClassHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<ClassDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var definition = await catalog.GetClassAsync(index, cancellationToken) ?? throw CatalogErrors.ClassNotFound();
        var levels = await catalog.ListClassLevelsAsync(definition.Index, cancellationToken);
        var subclasses = await catalog.ListSubclassesAsync(definition.Index, cancellationToken);
        var subclassLevels = await catalog.ListSubclassLevelsAsync(subclasses.Select(s => s.Index).ToList(), cancellationToken);
        var features = (await catalog.ListFeaturesByClassAsync(definition.Index, cancellationToken)).ToDictionary(f => f.Index);
        var startingEquipment = definition.StartingEquipment;
        var resolved = await texts.GetAsync(cancellationToken);
        var resolve = await StartingEquipmentResolver.PrepareAsync(catalog, [startingEquipment], resolved, cancellationToken);
        var toolProficiencies = await ToolProficiencies.ResolveAsync(catalog, definition.ProficiencyNames, cancellationToken);
        var t = resolved.For(definition.Source, definition.LocalizedJson);
        var rules = await catalog.ListLevelChoiceRulesAsync(definition.Index, cancellationToken);
        var names = (await Characters.PrerequisiteNames.LoadAsync(catalog, subclasses.Select(s => s.Prerequisites).Append(definition.Prerequisites), [], cancellationToken, [definition.Index])).In(resolved);
        string Name(string i) => names(i) ?? i;

        return new ClassDetailDto(
            definition.Index,
            t.Text("name", definition.Name),
            definition.HitDie,
            definition.SavingThrows,
            definition.ProficiencyNames,
            definition.SpellcastingAbility,
            definition.IsSpellcaster,
            definition.SpellcastingLevel,
            definition.IsPactCaster,
            t.Text("subclassFlavor", definition.SubclassFlavor),
            t.Text("startingEquipmentText", definition.StartingEquipmentText),
            resolve(startingEquipment, definition.Source),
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
                    Features(l.FeatureIndexes, features, resolved)))
                .ToList(),
            subclasses
                .Select(s => Subclass(s, subclassLevels, features, resolved, definition, Name))
                .ToList())
        {
            Source = definition.Source,
            ToolProficiencies = toolProficiencies,
            Description = t.Paragraphs("description", definition.Description),
            SubclassLevel = rules.Where(r => r.Kind == LevelChoiceKind.Subclass && r.SubclassIndex is null).Select(r => r.Level).Order().FirstOrDefault(definition.SubclassLevel),
            HasLevelOneChoices = rules.Any(Characters.LevelUpPlanner.IsInitialClassRule),
            Spellcasting = definition.Spellcasting is { } spellcasting ? ClassSpellcastingDto.From(spellcasting) : null,
            PreparedAtLevelOne = PreparedAtLevelOne(definition),
            SpellbookStartingSpells = definition.SpellbookStartingSpells,
            Multiclassing = definition.Multiclassing is { } multiclassing ? ClassMulticlassingDto.From(multiclassing) : null,
            Panel = PanelTexts.Resolve(definition.Panel, resolved, definition.Source),
            Color = definition.Color,
            Resources = definition.Resources.Select(r => ClassResourceDto.From(r, resolved)).ToList(),
            Auxiliary = definition.IsAuxiliary,
            PrerequisitesText = definition.IsAuxiliary
                ? t.NullableText("prerequisitesText", definition.PrerequisitesText) ?? PrerequisiteEvaluator.Text(definition.Prerequisites, Name, null)
                : null,
            CountsAsCasterLevel = definition.CountsAsCasterLevel,
            Provenance = CatalogProvenance.Parse(definition.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    private static PreparedParts? PreparedAtLevelOne(ClassDefinition definition) =>
        !definition.PreparesSpells ? null
        : PreparedFormula.Parts(definition.Spellcasting?.PreparedFormulaText, 1) is { } parts ? parts
        : definition.SpellcastingAbility is { } ability ? new PreparedParts(1 / Math.Max(1, definition.SpellcastingLevel), [ability])
        : null;

    private static SubclassDto Subclass(
        SubclassDefinition s,
        IReadOnlyList<SubclassLevel> subclassLevels,
        IReadOnlyDictionary<string, FeatureDefinition> features,
        ContentTexts resolved,
        ClassDefinition definition,
        Func<string, string> name)
    {
        var t = resolved.For(s.Source, s.LocalizedJson);
        return new SubclassDto(
            s.Index,
            t.Text("name", s.Name),
            t.Text("flavor", s.Flavor),
            t.Paragraphs("description", s.Description),
            subclassLevels
                .Where(l => l.SubclassIndex == s.Index)
                .OrderBy(l => l.Level)
                .Select(l => new SubclassLevelDto(l.Level, Features(l.FeatureIndexes, features, resolved)) { Grants = OriginGrantsDto.From(l.Grants, resolved, l.Source) })
                .ToList(),
            s.Source)
        {
            PrerequisitesText = t.NullableText("prerequisitesText", s.PrerequisitesText)
                ?? PrerequisiteEvaluator.Text(s.Prerequisites, name, definition.Index),
            Panel = PanelTexts.Resolve(s.Panel, resolved, s.Source),
            Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    private static List<FeatureDto> Features(IEnumerable<string> indexes, IReadOnlyDictionary<string, FeatureDefinition> features, ContentTexts resolved) =>
        indexes.Select(i => features.GetValueOrDefault(i)).OfType<FeatureDefinition>().Select(f => FeatureDto.From(f, resolved)).ToList();
}
