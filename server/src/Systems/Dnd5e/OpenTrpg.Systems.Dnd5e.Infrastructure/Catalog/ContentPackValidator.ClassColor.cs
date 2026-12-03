using System.Text.RegularExpressions;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? ClassColor(string path, string? color)
    {
        if (color is null)
        {
            return null;
        }

        if (!HexColor().IsMatch(color))
        {
            AddError(path, Strings.PackClassColorInvalid);
            return null;
        }

        return color.ToUpperInvariant();
    }

    [GeneratedRegex("^#[0-9A-Fa-f]{6}$")]
    private static partial Regex HexColor();
}
