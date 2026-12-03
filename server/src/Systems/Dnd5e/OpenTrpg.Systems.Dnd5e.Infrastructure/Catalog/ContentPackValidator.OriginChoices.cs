using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int MaxOriginChoose = 10;

    private static readonly string[] DamageTypeIndexes =
        ["acid", "bludgeoning", "cold", "fire", "force", "lightning", "necrotic", "piercing", "poison", "psychic", "radiant", "slashing", "thunder"];

    private readonly HashSet<string> _packDamageTypes = new(StringComparer.Ordinal);

    private readonly HashSet<string> _packConditions = new(StringComparer.Ordinal);

    private bool KnownDamageType(string type) =>
        DamageTypeIndexes.Contains(type, StringComparer.Ordinal)
        || _packDamageTypes.Contains(type)
        || (_context.Vocabularies?.TryGetValue(ReferenceEntry.DamageTypes, out var known) == true && known.Contains(type));

    private List<string> DamageTypes(string path, List<string?>? values)
    {
        var result = new List<string>();
        ForEachText(path, values, (itemPath, value) =>
        {
            var type = value.ToLowerInvariant();
            if (KnownDamageType(type))
            {
                result.Add(type);
            }
            else
            {
                AddError(itemPath, string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)));
            }
        });
        return result.Distinct(StringComparer.Ordinal).ToList();
    }

    private void ForEachOption(string path, List<PackOptionRefJson?>? options, Action<string, string, string?> action)
    {
        if (options is null)
        {
            return;
        }

        if (options.Count > MaxListEntries)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, MaxListEntries));
            return;
        }

        for (var i = 0; i < options.Count; i++)
        {
            var index = options[i]?.Index?.Trim();
            if (string.IsNullOrEmpty(index))
            {
                AddError($"{path}[{i}]", Strings.PackValueEmpty);
                continue;
            }

            action($"{path}[{i}]", index, NullableText($"{path}[{i}].name", options[i]!.Name, NameMaxLength));
        }
    }

    private List<OriginOption> Options(string path, List<PackOptionRefJson?>? options, int maxLength)
    {
        var result = new List<OriginOption>();
        ForEachOption(path, options, (itemPath, index, name) =>
        {
            if (index.Length > maxLength)
            {
                AddError(itemPath, string.Format(Strings.PackMaxCharacters, maxLength));
            }

            result.Add(new OriginOption(index, name ?? index));
        });
        return result;
    }

    private BreathWeaponInfo? BreathWeapon(string path, PackBreathWeaponJson breath)
    {
        var name = RequiredText($"{path}.name", breath.Name, NameMaxLength);
        var area = RequiredText($"{path}.area", breath.Area, ShortTextMaxLength);
        var save = breath.Save?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(save) || !Abilities.IsValid(save))
        {
            AddError($"{path}.save", Strings.PackAbilityUnknownHint);
            save = null;
        }

        var scale = Scale($"{path}.scale", breath.Scale);
        var (minKey, maxKey) = ScaleVariables.KeyRange(scale);
        var damage = LevelMap($"{path}.damageByLevel", breath.DamageByLevel, minKey, maxKey);
        if (damage is null)
        {
            AddError($"{path}.damageByLevel", Strings.PackDamageByCharacterLevel);
        }

        return save is null || damage is null || name.Length == 0 || area.Length == 0 || (breath.Scale is not null && scale is null)
            ? null
            : new BreathWeaponInfo(name, area, save, damage) { Scale = scale, Localized = Nested(path, breath, breath.Localized) };
    }
}
