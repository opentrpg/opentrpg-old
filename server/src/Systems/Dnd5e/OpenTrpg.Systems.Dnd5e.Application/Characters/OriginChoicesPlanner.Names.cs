using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesPlanner
{
    private static string NameOf(GroupContext context, string kind, OriginOption option) => kind switch
    {
        OriginChoiceKeys.SkillKind => context.Skills.FirstOrDefault(s => s.Index == option.Index)?.Name ?? option.Name,
        OriginChoiceKeys.ToolKind => context.Tools.FirstOrDefault(t => t.Index == option.Index)?.Name ?? option.Name,
        _ => option.Name,
    };

    private static Dictionary<string, (string? Source, string? LocalizedJson)> FixedTexts(GroupContext context, string kind, IEnumerable<OriginOption> options)
    {
        var result = new Dictionary<string, (string?, string?)>(StringComparer.Ordinal);
        foreach (var option in options)
        {
            if (kind == OriginChoiceKeys.SkillKind && context.Skills.FirstOrDefault(s => s.Index == option.Index) is { } skill)
            {
                result[option.Index] = (Dnd5eCatalogSources.Srd, skill.LocalizedJson);
            }
            else if (kind == OriginChoiceKeys.ToolKind && context.Tools.FirstOrDefault(t => t.Index == option.Index) is { } tool)
            {
                result[option.Index] = (tool.Source, tool.LocalizedJson);
            }
        }

        return result;
    }

    private static string ShownName(GroupContext context, string kind, OriginOption option) => kind switch
    {
        OriginChoiceKeys.SkillKind when context.Skills.FirstOrDefault(s => s.Index == option.Index) is { } skill =>
            context.Texts.Name(Dnd5eCatalogSources.Srd, skill.LocalizedJson, skill.Name),
        OriginChoiceKeys.ToolKind when context.Tools.FirstOrDefault(t => t.Index == option.Index) is { } tool =>
            context.Texts.Name(tool.Source, tool.LocalizedJson, tool.Name),
        _ => NameOf(context, kind, option),
    };

    private async Task<Func<string, string>> CantripListNamesAsync(IEnumerable<string?> lists, ContentTexts texts, CancellationToken cancellationToken)
    {
        var indexes = lists.OfType<string>().Where(l => l != ChoiceFilter.AnyList).Distinct(StringComparer.Ordinal).ToList();
        var names = indexes.Count == 0 ? [] : (await catalog.ListClassesByIndexAsync(indexes, cancellationToken)).ToDictionary(c => c.Index, c => SheetCatalog.NameOf(c, texts), StringComparer.Ordinal);
        return index => names.GetValueOrDefault(index) ?? BreakdownLabels.Class(index);
    }

    private static GroupOption SkillOption(SkillDefinition skill) => new(skill.Index, skill.Name, OriginOptionDescriptions.Skill(skill, skill.Name), LocalizedJson: skill.LocalizedJson);

    private static GroupOption ToolOption(ItemTemplate item) => new(item.Index ?? string.Empty, item.Name, OriginOptionDescriptions.Tool(item), item);
}
