using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? CreatureSameAs(string path, string? value)
    {
        if (value is null)
        {
            return null;
        }

        var index = value.Trim();
        if (IsBasePack)
        {
            AddError(path, Strings.PackSameAsInBasePack);
            return null;
        }

        if (index.Length is 0 or > IndexMaxLength || !IndexPattern().IsMatch(index))
        {
            AddError(path, string.Format(Strings.PackIndexInvalid, IndexMaxLength));
            return null;
        }

        if (index.StartsWith($"{_id}-", StringComparison.Ordinal))
        {
            AddError(path, string.Format(Strings.PackSameAsPrefix, _id));
            return null;
        }

        return index;
    }
}
