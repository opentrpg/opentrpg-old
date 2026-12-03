using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesPlanner
{
    private sealed record GroupContext(
        Dnd5eCharacter Character,
        IReadOnlyList<SkillDefinition> Skills,
        IReadOnlyList<ItemTemplate> Tools,
        IReadOnlyList<RaceChoices> Sources);

    private const int MaxCategoryTools = 500;

    private sealed record GroupOption(string Index, string Name, IReadOnlyList<string> Description, ItemTemplate? Item = null);

    private static readonly (string Segment, string Kind, ProficiencyType Type)[] GroupKinds =
    [
        (OriginChoiceKeys.Skills, OriginChoiceKeys.SkillKind, ProficiencyType.Skill),
        (OriginChoiceKeys.Tools, OriginChoiceKeys.ToolKind, ProficiencyType.Tool),
        (OriginChoiceKeys.Languages, OriginChoiceKeys.LanguageKind, ProficiencyType.Language),
    ];

    private static IReadOnlyList<GrantGroup> GroupsOf(RaceChoices choices, string kind) => kind switch
    {
        OriginChoiceKeys.SkillKind => choices.Skills,
        OriginChoiceKeys.LanguageKind => choices.Languages,
        _ => choices.Tools,
    };

    private static IEnumerable<PlannedOriginChoice> PlanGroups(GroupContext context, string prefix, string source, RaceChoices choices, string origin)
    {
        var character = context.Character;
        foreach (var (segment, kind, type) in GroupKinds)
        {
            var granted = context.Sources.SelectMany(s => GroupsOf(s, kind)).SelectMany(g => g.Fixed).Select(f => f.Index).ToHashSet(StringComparer.OrdinalIgnoreCase);
            foreach (var group in GroupsOf(choices, kind))
            {
                var key = OriginChoiceKeys.Group(prefix, segment, group.Key);
                var name = string.Format(
                    kind switch { OriginChoiceKeys.SkillKind => Strings.CharOriginSkillsName, OriginChoiceKeys.ToolKind => Strings.CharOriginToolsName, _ => Strings.CharOriginLanguagesName },
                    origin);
                var options = group.Choose == 0 ? [] : GroupOptions(context, kind, group).Select(o => Option(character, key, type, o, granted)).ToList();
                var freeText = group.Choose > 0 && (kind == OriginChoiceKeys.LanguageKind ? group.From.Count == 0 : kind == OriginChoiceKeys.ToolKind && options.Count == 0);
                yield return new PlannedOriginChoice(
                    key,
                    name,
                    kind,
                    source,
                    group.Choose,
                    Required(kind, group.Choose, options, freeText),
                    null,
                    freeText,
                    kind == OriginChoiceKeys.LanguageKind ? Strings.CharOriginLanguagesOptional
                        : kind == OriginChoiceKeys.ToolKind && group.Choose > 0 ? OriginOptionDescriptions.ToolChoiceNote(group.Choose)
                        : string.Empty,
                    options)
                {
                    Fixed = group.Fixed.Select(f => new ChoiceItem(f.Index, NameOf(context, kind, f))).ToList(),
                    Label = group.Label,
                    LabelLocalized = group.Localized,
                    TextSource = choices.TextSource,
                };

                var grantKey = OriginChoiceKeys.GroupGrant(prefix, segment, group.Key);
                var held = group.Fixed.Where(f => HeldElsewhere(character, type, kind, f.Index, grantKey)).Select(f => NameOf(context, kind, f)).ToList();
                var insteadKey = key + OriginChoiceKeys.InsteadSuffix;
                if (held.Count == 0)
                {
                    continue;
                }

                var any = AnyOptions(context, kind).Select(o => Option(character, insteadKey, type, o, granted)).ToList();
                var anyFree = kind == OriginChoiceKeys.LanguageKind || (kind == OriginChoiceKeys.ToolKind && any.Count == 0);
                yield return new PlannedOriginChoice(
                    insteadKey,
                    string.Format(Strings.CharOriginInsteadName, name, string.Join(", ", held)),
                    kind,
                    source,
                    held.Count,
                    Required(kind == OriginChoiceKeys.LanguageKind ? OriginChoiceKeys.SkillKind : kind, held.Count, any, anyFree),
                    null,
                    anyFree && held.Count > 0,
                    string.Format(Strings.CharOriginInsteadNote, string.Join(", ", held)),
                    any)
                {
                    Label = group.Label,
                    LabelLocalized = group.Localized,
                    TextSource = choices.TextSource,
                };
            }
        }
    }

    private async Task<IReadOnlyList<ItemTemplate>> ToolsAsync(IReadOnlyList<RaceChoices> sources, CancellationToken cancellationToken)
    {
        var groups = sources.SelectMany(s => s.Tools).ToList();
        if (groups.Count == 0)
        {
            return [];
        }

        var indexes = groups.SelectMany(g => g.Fixed.Concat(g.From)).Select(o => o.Index).Distinct(StringComparer.Ordinal).ToList();
        var categories = groups.Select(g => g.FromCategory?.Category).OfType<string>().Append(ItemCategory.Tool.Key()).Distinct(StringComparer.Ordinal).ToList();
        var byIndex = indexes.Count > 0 ? await catalog.ListCatalogItemsByIndexAsync(indexes, cancellationToken) : [];
        var byCategory = (await catalog.SearchSrdItemsAsync(new ItemFilter(null, null) { Categories = categories }, 0, MaxCategoryTools, cancellationToken)).Items;
        return byIndex.Concat(byCategory.Where(t => byIndex.All(i => i.Index != t.Index))).ToList();
    }

    private static int Required(string kind, int choose, IReadOnlyList<PlannedOption> options, bool freeText) =>
        kind == OriginChoiceKeys.LanguageKind ? 0
        : freeText ? choose
        : Math.Min(choose, options.Count(o => o.Eligible));

    private static PlannedOption Option(Dnd5eCharacter character, string key, ProficiencyType type, GroupOption option, IReadOnlySet<string> granted)
    {
        var own = character.OriginChoice(key)?.Selection.Selected.Any(s => s.Index == option.Index) ?? false;
        var reason = own ? null
            : granted.Contains(option.Index) ? Strings.CharOriginGrantedByGroup
            : character.FindProficiency(type, option.Index) is not null ? Strings.CharPlanProficiencyAlreadyHave
            : null;
        return new PlannedOption(option.Index, option.Name, option.Description, null, reason is null, reason, null, null, [])
        {
            ItemId = option.Item?.Id.ToString(),
        };
    }

    private static bool HeldElsewhere(Dnd5eCharacter character, ProficiencyType type, string kind, string index, string grantKey)
    {
        if (character.FindProficiency(type, index) is not { } proficiency)
        {
            return false;
        }

        if (proficiency.Source is not (ProficiencySource.Race or ProficiencySource.Background))
        {
            return true;
        }

        var rank = OriginRank(grantKey);
        return character.OriginChoices.Any(c => c.Key != grantKey
            && OriginRank(c.Key) < rank
            && c.Selection.Kind == kind
            && c.Selection.Selected.Any(s => string.Equals(s.Index, index, StringComparison.OrdinalIgnoreCase)));
    }

    private static int OriginRank(string key) =>
        OriginChoiceKeys.IsSubrace(key) ? 1
        : key.StartsWith(OriginChoiceKeys.RacePrefix, StringComparison.Ordinal) ? 0
        : OriginChoiceKeys.IsBackground(key) ? 2
        : 3;

    private static string NameOf(GroupContext context, string kind, OriginOption option) => kind switch
    {
        OriginChoiceKeys.SkillKind => context.Skills.FirstOrDefault(s => s.Index == option.Index)?.Name ?? option.Name,
        OriginChoiceKeys.ToolKind => context.Tools.FirstOrDefault(t => t.Index == option.Index)?.Name ?? option.Name,
        _ => option.Name,
    };

    private static IEnumerable<GroupOption> GroupOptions(GroupContext context, string kind, GrantGroup group)
    {
        if (kind == OriginChoiceKeys.ToolKind && group.FromCategory is { } category)
        {
            return context.Tools
                .Where(t => t.Category == category.Category && (category.Subcategory is null || string.Equals(t.Subcategory, category.Subcategory, StringComparison.OrdinalIgnoreCase)))
                .Select(ToolOption);
        }

        return group.From.Count == 0
            ? kind == OriginChoiceKeys.ToolKind ? [] : AnyOptions(context, kind)
            : group.From.Select(o => kind switch
            {
                OriginChoiceKeys.SkillKind => context.Skills.FirstOrDefault(s => s.Index == o.Index) is { } skill
                    ? new GroupOption(o.Index, skill.Name, OriginOptionDescriptions.Skill(skill, skill.Name))
                    : new GroupOption(o.Index, o.Name, OriginOptionDescriptions.Skill(null, o.Name)),
                OriginChoiceKeys.ToolKind => context.Tools.FirstOrDefault(t => t.Index == o.Index) is { } item
                    ? ToolOption(item)
                    : new GroupOption(o.Index, o.Name, OriginOptionDescriptions.Tool(null)),
                _ => new GroupOption(o.Index, o.Index, OriginOptionDescriptions.Language(o.Index)),
            });
    }

    private static IEnumerable<GroupOption> AnyOptions(GroupContext context, string kind) => kind switch
    {
        OriginChoiceKeys.SkillKind => context.Skills.Select(s => new GroupOption(s.Index, s.Name, OriginOptionDescriptions.Skill(s, s.Name))),
        OriginChoiceKeys.ToolKind => context.Tools.Where(t => t.Category == ItemCategory.Tool.Key()).OrderBy(t => t.Name, StringComparer.Ordinal).Select(ToolOption),
        _ => SrdLanguages.All.Select(n => new GroupOption(n, n, OriginOptionDescriptions.Language(n))),
    };

    private static GroupOption ToolOption(ItemTemplate item) => new(item.Index ?? string.Empty, item.Name, OriginOptionDescriptions.Tool(item), item);
}
