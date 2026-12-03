using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private List<ItemModifier> ItemModifiers(string path, List<PackModifierJson?>? list)
    {
        var modifiers = new List<ItemModifier>();
        if (list is { Count: > Dnd5eItemLimits.MaxModifiers })
        {
            AddError(path, string.Format(Strings.PackItemMaxModifiers, Dnd5eItemLimits.MaxModifiers));
            return modifiers;
        }

        ForEach(path, list, (modifierPath, modifier) =>
        {
            if (string.IsNullOrWhiteSpace(modifier.Kind))
            {
                AddError($"{modifierPath}.kind", Strings.PackRequiredField);
                return;
            }

            if (!EnumNames.TryParse<ItemModifierKind>(modifier.Kind.Trim(), out var kind) || !ItemModifier.IsItemKind(kind))
            {
                AddError($"{modifierPath}.kind", string.Format(Strings.PackModifierKindUnknown, string.Join(", ", Enum.GetValues<ItemModifierKind>().Where(ItemModifier.IsItemKind))));
                return;
            }

            if (modifier.Value is not { } value)
            {
                AddError($"{modifierPath}.value", Strings.PackRequiredField);
                return;
            }

            var candidate = new ItemModifier(kind, modifier.Target, value);
            if (candidate.Validate() is { } error)
            {
                AddError(modifierPath, error);
                return;
            }

            modifiers.Add(candidate.Normalize());
        });
        return modifiers;
    }
}
