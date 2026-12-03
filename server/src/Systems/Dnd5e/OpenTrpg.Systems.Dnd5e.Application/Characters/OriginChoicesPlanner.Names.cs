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

    private static string ShownName(GroupContext context, string kind, OriginOption option) => kind switch
    {
        OriginChoiceKeys.SkillKind when context.Skills.FirstOrDefault(s => s.Index == option.Index) is { } skill =>
            context.Texts.Name(Dnd5eCatalogSources.Srd, skill.LocalizedJson, skill.Name),
        OriginChoiceKeys.ToolKind when context.Tools.FirstOrDefault(t => t.Index == option.Index) is { } tool =>
            context.Texts.Name(tool.Source, tool.LocalizedJson, tool.Name),
        _ => NameOf(context, kind, option),
    };
}
