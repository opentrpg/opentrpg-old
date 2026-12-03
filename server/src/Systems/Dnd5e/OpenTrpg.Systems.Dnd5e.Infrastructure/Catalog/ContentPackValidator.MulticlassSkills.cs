using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private static readonly IReadOnlyList<string> MulticlassSkillSources = ["class", "any"];

    private bool MulticlassSkillsFrom(string path, string? value, int skills)
    {
        var source = value?.Trim().ToLowerInvariant();
        if (source is null)
        {
            if (skills > 0)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return false;
        }

        if (!MulticlassSkillSources.Contains(source))
        {
            AddError(path, string.Format(Strings.PackAllowedValues, string.Join(", ", MulticlassSkillSources)));
        }

        return source == "any";
    }
}
