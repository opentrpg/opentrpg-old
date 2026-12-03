using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static class Dnd5eRequirements
{
    private static readonly string[] TextPrefixes = ["Prerequisites:", "Prerequisite:", "Prerrequisitos:", "Prerrequisito:", "Requisitos:", "Requisito:"];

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

    public static RequirementDto Level(int required, int have, string className, string? source = null) =>
        RequirementDto.Evaluated(string.Format(Strings.CharReqClassLevel, required, className), have >= required, string.Format(Strings.CharReqHave, have), source);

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

    public static ElementUsesDto? UsesOf(IEnumerable<CharacterResourceDto> resources, string sourceKind, string index) =>
        resources.FirstOrDefault(r => r.SourceKind == sourceKind && r.SourceIndex == index && r.Max > 0) is { } resource
            ? Uses(resource)
            : null;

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

        return [RequirementDto.Evaluated(Strings.CharReqPrepared, spell.IsPrepared, Strings.CharReqNotPrepared)];
    }
}
