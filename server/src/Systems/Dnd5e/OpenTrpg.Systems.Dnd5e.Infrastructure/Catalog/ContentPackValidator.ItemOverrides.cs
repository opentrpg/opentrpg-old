using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const int MaxItemOverrides = 500;

    private void ItemOverrides(List<PackItemOverrideJson?>? overrides, ContentPackRows rows)
    {
        if (overrides is null)
        {
            return;
        }

        if (IsBasePack)
        {
            AddError("itemOverrides", Strings.PackBaseDoesNotOverrideItems);
            return;
        }

        if (overrides.Count > MaxItemOverrides)
        {
            AddError("itemOverrides", string.Format(Strings.PackMaxEntries, MaxItemOverrides));
            return;
        }

        var seen = new HashSet<string>(StringComparer.Ordinal);
        ForEach("itemOverrides", overrides, (path, entry) =>
        {
            var item = RequiredText($"{path}.item", entry.Item, IndexMaxLength);
            var description = OverrideDescription($"{path}.description", entry.Description);
            if (item.Length == 0)
            {
                return;
            }

            if (!seen.Add(item))
            {
                AddError($"{path}.item", string.Format(Strings.PackItemOverrideDuplicate, item));
                return;
            }

            if (item.StartsWith($"{_id}-", StringComparison.Ordinal))
            {
                AddError($"{path}.item", string.Format(Strings.PackItemOverrideOwn, item));
                return;
            }

            if (_context.SrdItems?.Contains(item) != true)
            {
                AddError($"{path}.item", string.Format(Strings.PackItemOverrideNotFound, item));
                return;
            }

            if (description is null)
            {
                return;
            }

            rows.ItemOverrides.Add(new ItemDescriptionOverride { Source = _id, ItemIndex = item, Description = description });
        });
    }

    private List<string>? OverrideDescription(string path, List<string?>? value)
    {
        if (value is null || value.Count == 0)
        {
            AddError(path, Strings.PackRequiredParagraph);
            return null;
        }

        var blank = false;
        for (var i = 0; i < value.Count; i++)
        {
            if (string.IsNullOrWhiteSpace(value[i]))
            {
                AddError($"{path}[{i}]", Strings.PackParagraphEmpty);
                blank = true;
            }
        }

        var paragraphs = Paragraphs(path, value);
        return blank || paragraphs.Count == 0 ? null : paragraphs;
    }
}
