using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using M = OpenTrpg.Systems.Dnd5e.Domain.Catalog.EntityMergeValues;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private EntityInsideRule? EntityInsideOf(string path, PackEntityInsideJson? inside)
    {
        if (inside is null)
        {
            return null;
        }

        var modifiers = inside.Modifiers is null ? [] : LevelChoiceJson.ParseModifiers(ChoiceModifiers($"{path}.modifiers", inside.Modifiers));
        return new EntityInsideRule
        {
            Merge = inside.Merge is null ? null : EntityMergeOf($"{path}.merge", inside.Merge),
            Suspend = inside.Suspend is null ? null : EntitySuspendOf($"{path}.suspend", inside.Suspend),
            Modifiers = modifiers,
        };
    }

    private EntityMergeRule EntityMergeOf(string path, PackEntityMergeJson merge)
    {
        var abilities = new Dictionary<string, string>(StringComparer.Ordinal);
        foreach (var (ability, value) in merge.Abilities ?? [])
        {
            if (!Abilities.IsValid(ability))
            {
                AddError($"{path}.abilities.{ability}", Strings.PackAbilityUnknownHint);
            }
            else if (MergeValue($"{path}.abilities.{ability}", M.Abilities, value) is { } mode)
            {
                abilities[ability] = mode;
            }
        }

        return new EntityMergeRule
        {
            ArmorClass = MergeValue($"{path}.armorClass", M.ArmorClass, merge.ArmorClass),
            HitPoints = MergeValue($"{path}.hitPoints", M.HitPoints, merge.HitPoints),
            Speed = MergeValue($"{path}.speed", M.Speed, merge.Speed),
            Size = MergeValue($"{path}.size", M.Size, merge.Size),
            Abilities = abilities,
            SavingThrows = MergeValue($"{path}.savingThrows", M.SavingThrows, merge.SavingThrows),
            Skills = MergeValue($"{path}.skills", M.Skills, merge.Skills),
            Resistances = MergeValue($"{path}.resistances", M.Resistances, merge.Resistances),
            Attacks = MergeValue($"{path}.attacks", M.Attacks, merge.Attacks),
            Spellcasting = MergeValue($"{path}.spellcasting", M.Spellcasting, merge.Spellcasting),
        };
    }

    private string? MergeValue(string path, string field, string? value)
    {
        var text = value?.Trim();
        if (text is null)
        {
            return null;
        }

        var allowed = M.Allowed[field];
        if (allowed.Contains(text, StringComparer.Ordinal))
        {
            return text;
        }

        AddError(path, OneOf([.. allowed]));
        return null;
    }

    private EntitySuspendRule EntitySuspendOf(string path, PackEntitySuspendJson suspend)
    {
        var features = new List<string>();
        ForEachText($"{path}.features", suspend.Features, (featurePath, value) =>
        {
            if (Reference(featurePath, value) is { } index)
            {
                features.Add(index);
            }
        });
        var kinds = new List<string>();
        ForEachText($"{path}.modifierKinds", suspend.ModifierKinds, (kindPath, value) =>
        {
            if (EnumNames.TryParse<ItemModifierKind>(value, out var kind))
            {
                kinds.Add(kind.ToString());
            }
            else
            {
                AddError(kindPath, string.Format(Strings.PackModifierKindUnknown, string.Join(", ", Enum.GetNames<ItemModifierKind>())));
            }
        });
        return new EntitySuspendRule
        {
            Features = [.. features.Distinct(StringComparer.Ordinal)],
            ModifierKinds = [.. kinds.Distinct(StringComparer.Ordinal)],
            Armor = suspend.Armor ?? false,
        };
    }
}
