using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal enum GrantGroupKind
{
    Skill,
    Language,
    Tool,
}

internal sealed partial class ContentPackValidator
{
    private const int GrantGroupKeyMaxLength = 40;

    private List<GrantGroup> GrantGroups(string path, List<PackGrantGroupJson?>? groups, GrantGroupKind kind)
    {
        var result = new List<GrantGroup>();
        var keys = new HashSet<string>(StringComparer.Ordinal);
        var fixedSeen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        ForEach(path, groups, (groupPath, group) =>
        {
            var key = RequiredText($"{groupPath}.key", group.Key, GrantGroupKeyMaxLength);
            if (key.Length > 0 && !IndexPattern().IsMatch(key))
            {
                AddError($"{groupPath}.key", Strings.PackKeyLowercaseChars);
            }
            else if (key.Length > 0 && !keys.Add(key))
            {
                AddError($"{groupPath}.key", Strings.PackGroupKeyRepeated);
            }

            var label = NullableText($"{groupPath}.label", group.Label, NameMaxLength);
            var fixedOptions = GrantOptions($"{groupPath}.fixed", group.Fixed, kind);
            for (var i = 0; i < fixedOptions.Count; i++)
            {
                if (!fixedSeen.Add(fixedOptions[i].Index))
                {
                    AddError($"{groupPath}.fixed[{i}]", string.Format(Strings.PackGroupFixedRepeated, fixedOptions[i].Index));
                }
            }

            var from = GrantOptions($"{groupPath}.from", group.From, kind);
            var choose = group.Choose is null ? 0 : RequiredInt($"{groupPath}.choose", group.Choose, 0, MaxOriginChoose) ?? 0;
            var category = group.FromCategory is { } filter ? ItemCategoryFilter($"{groupPath}.fromCategory", filter, kind) : null;
            if (group.FromCategory is not null && group.From is not null)
            {
                AddError($"{groupPath}.fromCategory", Strings.PackGroupFromOrCategory);
            }

            if (from.Count > 0 && choose > from.Count)
            {
                AddError($"{groupPath}.choose", Strings.PackGroupChooseExceedsFrom);
            }

            if (fixedOptions.Count == 0 && choose == 0)
            {
                AddError(groupPath, Strings.PackGroupEmpty);
            }

            result.Add(new GrantGroup(key, fixedOptions, choose, from) { Label = label, FromCategory = category, Localized = Nested(groupPath, group, group.Localized) });
        });
        return result;
    }

    private List<OriginOption> GrantOptions(string path, List<PackOptionRefJson?>? options, GrantGroupKind kind)
    {
        if (kind == GrantGroupKind.Language)
        {
            return Options(path, options, ShortTextMaxLength);
        }

        if (kind == GrantGroupKind.Tool)
        {
            var tools = Options(path, options, IndexMaxLength);
            for (var i = 0; i < tools.Count; i++)
            {
                ToolReference($"{path}[{i}]", tools[i].Index);
            }

            return tools;
        }

        var skills = new List<OriginOption>();
        ForEachOption(path, options, (itemPath, value, label) =>
        {
            var key = value.ToLowerInvariant();
            if (_skills.TryGetValue(key, out var name))
            {
                skills.Add(new OriginOption(key, label ?? name));
            }
            else
            {
                AddError(itemPath, string.Format(Strings.PackSkillUnknown, value));
            }
        });
        return skills;
    }

    private ItemCategoryFilter? ItemCategoryFilter(string path, PackItemCategoryFilterJson filter, GrantGroupKind kind)
    {
        if (kind != GrantGroupKind.Tool)
        {
            AddError(path, Strings.PackGroupCategoryToolsOnly);
            return null;
        }

        var category = filter.Category?.Trim();
        if (ItemCategories.Find(category) is not { } known)
        {
            AddError($"{path}.category", string.Format(Strings.PackCategoryUnknown, string.Join(", ", Enum.GetNames<ItemCategory>())));
            return null;
        }

        return new ItemCategoryFilter(known.Key(), NullableText($"{path}.subcategory", filter.Subcategory, ShortTextMaxLength));
    }
}
