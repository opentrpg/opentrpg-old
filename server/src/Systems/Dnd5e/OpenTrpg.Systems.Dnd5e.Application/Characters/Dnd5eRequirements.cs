using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

/// <summary>
/// The D&amp;D 5e side of the requirements contract of the core (phase 38, ADR 0010): translates the structured
/// prerequisites of the content packs (<c>minLevel</c>, abilities, <c>anyOf</c>, <c>options</c>, <c>subclasses</c>,
/// <c>races</c>, <c>proficiency</c>, <c>spellcasting</c>, <c>classFeature</c>...) into <see cref="RequirementDto"/>s
/// and the narrative <c>prerequisitesText</c> into <see cref="RequirementStates.Judged"/>.
/// </summary>
public static class Dnd5eRequirements
{
    private static readonly string[] TextPrefixes = ["Prerequisites:", "Prerequisite:", "Prerrequisitos:", "Prerrequisito:", "Requisitos:", "Requisito:"];

    /// <summary>
    /// The requirements of an option, feat, subclass or auxiliary class evaluated against <paramref name="facts"/>.
    /// <paramref name="prerequisitesText"/> becomes a judged requirement when there are no structured prerequisites
    /// (the text is then the only condition), or always with <paramref name="narrativeText"/> (auxiliary classes,
    /// whose text adds to the structured ones). When both exist on an option, the text is the literal of the structured
    /// version (<c>docs/content-packs.md</c>) and is not repeated.
    /// </summary>
    public static IReadOnlyList<RequirementDto> FromPrerequisites(
        OptionPrerequisites prerequisites,
        string? prerequisitesText,
        PrerequisiteFacts facts,
        string? source = null,
        bool narrativeText = false)
    {
        ArgumentNullException.ThrowIfNull(prerequisites);
        ArgumentNullException.ThrowIfNull(facts);
        var result = PrerequisiteEvaluator.Checks(prerequisites, facts)
            .Select(c => RequirementDto.Evaluated(c.Label, c.Met, c.Have, source))
            .ToList();
        if ((prerequisites.IsEmpty || narrativeText) && Judged(prerequisitesText, source) is { } judged)
        {
            result.Add(judged);
        }

        return result;
    }

    /// <summary>
    /// The requirements of an element whose conditions cannot be evaluated (no character, or no data): the structured
    /// ones as <see cref="RequirementStates.Unknown"/> and the narrative text as judged.
    /// </summary>
    public static IReadOnlyList<RequirementDto> Unevaluated(OptionPrerequisites prerequisites, string? prerequisitesText, Func<string, string> name, string? classIndex = null, string? source = null)
    {
        ArgumentNullException.ThrowIfNull(prerequisites);
        var result = new List<RequirementDto>();
        if (PrerequisiteEvaluator.Text(prerequisites, name, classIndex) is { } text)
        {
            result.Add(RequirementDto.Unknown(text, source));
        }

        if (prerequisites.IsEmpty && Judged(prerequisitesText, source) is { } judged)
        {
            result.Add(judged);
        }

        return result;
    }

    /// <summary>A narrative condition ("Haber estudiado con un maestro"), without a leading "Prerequisite:"; null when empty.</summary>
    public static RequirementDto? Judged(string? text, string? source = null)
    {
        var label = text?.Trim();
        if (string.IsNullOrEmpty(label))
        {
            return null;
        }

        foreach (var prefix in TextPrefixes)
        {
            if (label.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
            {
                label = label[prefix.Length..].TrimStart();
                break;
            }
        }

        return label.Length == 0 ? null : RequirementDto.Judged(char.ToUpperInvariant(label[0]) + label[1..], source);
    }

    /// <summary>"Nivel 5 de Guerrero": the class level a feature is gained at.</summary>
    public static RequirementDto Level(int required, int have, string className, string? source = null) =>
        RequirementDto.Evaluated($"Nivel {required} de {className}", have >= required, $"Tienes {have}", source);

    /// <summary>The uses of an element from the resource it grants: what is left, the maximum and its breakdown.</summary>
    public static ElementUsesDto Uses(CharacterResourceDto resource)
    {
        ArgumentNullException.ThrowIfNull(resource);
        return new ElementUsesDto(Math.Clamp(resource.Max - resource.Used, 0, Math.Max(resource.Max, 0)), resource.Max, resource.Recharge)
        {
            MaxBreakdown = resource.Breakdown is { } breakdown
                ? new ValueBreakdown(breakdown.Total, breakdown.Parts.Select(p => new BreakdownPart(p.Source, p.Label, p.Value)).ToList())
                : null,
        };
    }

    /// <summary>The resource an element grants (by <see cref="CharacterResourceDto.SourceKind"/> and index), or null.</summary>
    public static ElementUsesDto? UsesOf(IEnumerable<CharacterResourceDto> resources, string sourceKind, string index) =>
        resources.FirstOrDefault(r => r.SourceKind == sourceKind && r.SourceIndex == index && r.Max > 0) is { } resource
            ? Uses(resource)
            : null;

    /// <summary>
    /// The requirements of a spell of the character: a class that prepares its spells must have it prepared (cantrips
    /// and always-prepared spells excepted), the same rule the app uses to offer "Lanzar".
    /// </summary>
    public static IReadOnlyList<RequirementDto> Spell(SpellDefinition? definition, CharacterSpell spell, CharacterSheet sheet)
    {
        ArgumentNullException.ThrowIfNull(spell);
        ArgumentNullException.ThrowIfNull(sheet);
        if (definition is null)
        {
            return [];
        }

        var casting = sheet.Spellcasting.FirstOrDefault(c => c.ClassIndex == spell.ClassIndex);
        if (definition.Level == 0 || spell.AlwaysPrepared || casting?.PreparedMax is null)
        {
            return [];
        }

        return [RequirementDto.Evaluated("Preparado", spell.IsPrepared, "No lo tienes preparado")];
    }
}
