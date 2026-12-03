using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private List<string> SpeedTags(string path, List<string?>? tags)
    {
        var result = new List<string>();
        if (tags is { Count: > SpeedDto.MaxTags })
        {
            AddError(path, string.Format(Strings.PackMaxEntries, SpeedDto.MaxTags));
            return result;
        }

        ForEachText(path, tags, (tagPath, value) =>
        {
            var tag = value.Trim();
            if (tag.Length > SpeedDto.TagMaxLength || !IndexPattern().IsMatch(tag))
            {
                AddError(tagPath, string.Format(Strings.PackIndexInvalid, SpeedDto.TagMaxLength));
            }
            else if (!result.Contains(tag, StringComparer.Ordinal))
            {
                result.Add(tag);
            }
        });
        return result;
    }

    private Dictionary<string, SpeedDto> CreatureSpeeds(string path, Dictionary<string, PackSpeedJson?>? speeds)
    {
        var result = new Dictionary<string, SpeedDto>(StringComparer.Ordinal);
        foreach (var (key, speed) in speeds ?? [])
        {
            var speedPath = $"{path}.{key}";
            var tags = SpeedTags($"{speedPath}.tags", speed?.Tags);
            if (RequiredInt(speed?.Tags is null ? speedPath : $"{speedPath}.value", speed?.Value, 0, 1000) is { } feet)
            {
                result[key.Trim().ToLowerInvariant()] = new SpeedDto(feet, tags);
            }
        }

        return result;
    }
}
