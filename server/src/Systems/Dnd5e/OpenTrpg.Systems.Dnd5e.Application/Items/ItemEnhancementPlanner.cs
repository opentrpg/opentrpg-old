using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed class ItemEnhancementPlanner(ICatalogRepository catalog, IItemTemplateRepository itemTemplates)
{
    public async Task<ItemEnhancementGrant?> GrantAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var classes = character.Classes.Select(c => c.ClassIndex).Distinct(StringComparer.Ordinal).ToList();
        var subclasses = character.Classes.Select(c => c.SubclassIndex).OfType<string>().Distinct(StringComparer.Ordinal).ToList();
        return ItemEnhancementGrants.Find(character, await catalog.ListFeatureEffectsAsync(classes, subclasses, cancellationToken));
    }

    public async Task<ItemEnhancementFeatureDto> FeatureDtoAsync(ItemEnhancementGrant grant, CancellationToken cancellationToken)
    {
        var options = await catalog.ListOptionsBySetAsync(grant.Rule.OptionSets, cancellationToken);
        return new ItemEnhancementFeatureDto(
            grant.Feature.Index,
            grant.Feature.Name,
            grant.Feature.ClassIndex,
            grant.ClassLevel,
            grant.MaxPerItem,
            options
                .Where(o => o.ItemEffects is not null)
                .Select(o => new ItemEnhancementOptionDto(
                    o.Index,
                    o.Name,
                    o.Description,
                    o.Prerequisites.MinLevel,
                    o.Prerequisites.Options,
                    (o.Prerequisites.MinLevel ?? 0) <= grant.ClassLevel,
                    ItemEffectsDto.From(o.ItemEffects!)))
                .ToList());
    }

    public async Task<(IReadOnlyList<string> Options, string ItemName)> ValidateAsync(
        Dnd5eCharacter character,
        CharacterItem item,
        IReadOnlyList<string> indexes,
        ItemEnhancementGrant? grant,
        CancellationToken cancellationToken)
    {
        var cleaned = indexes.Select(i => i.Trim()).Where(i => i.Length > 0).Distinct(StringComparer.Ordinal).ToList();
        var templates = await InventoryView.LoadTemplatesAsync(itemTemplates, [item.TemplateId], cancellationToken);
        var effective = InventoryView.Resolve(templates, item);
        if (cleaned.Count > 0 && ItemEffects.KindOf(effective) is null)
        {
            throw AppException.Validation("options", string.Format(Strings.ItemNotEnhanceable, effective.Name));
        }

        var definitions = (await catalog.ListOptionsByIndexAsync(cleaned, cancellationToken)).ToDictionary(o => o.Index, StringComparer.Ordinal);
        for (var i = 0; i < cleaned.Count; i++)
        {
            var field = $"options[{i}]";
            if (!definitions.TryGetValue(cleaned[i], out var option) || option.ItemEffects is not { } effects)
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementUnknown, cleaned[i]));
            }

            if (!effects.AppliesToItem(effective))
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementNotApplicable, option.Name, effective.Name));
            }

            if (grant is null)
            {
                continue;
            }

            if (!grant.Rule.OptionSets.Contains(option.SetId, StringComparer.Ordinal))
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementNotInSet, option.Name, grant.Feature.Name));
            }

            if (option.Prerequisites.MinLevel is { } minLevel && minLevel > grant.ClassLevel)
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementLevelRequired, option.Name, minLevel, grant.Feature.Name));
            }

            if (option.Prerequisites.Options.FirstOrDefault(required => !cleaned.Contains(required, StringComparer.Ordinal)) is { } missing)
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementPrerequisite, option.Name, missing));
            }
        }

        if (grant is not null && cleaned.Count > grant.MaxPerItem)
        {
            throw AppException.Validation("options", string.Format(Strings.ItemEnhancementMaxPerItem, grant.Feature.Name, grant.MaxPerItem));
        }

        return (cleaned, effective.Name);
    }
}
