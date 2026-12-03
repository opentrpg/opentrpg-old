using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed class ItemEnhancementPlanner(ICatalogRepository catalog, IItemTemplateRepository itemTemplates, IContentTextSource texts)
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
        var resolved = await texts.GetAsync(cancellationToken);
        return new ItemEnhancementFeatureDto(
            grant.Feature.Index,
            FeatureName(grant, resolved),
            grant.Feature.ClassIndex,
            grant.ClassLevel,
            grant.MaxPerItem,
            options
                .Where(o => o.ItemEffects is not null)
                .Select(o => (o, t: resolved.For(o.Source, o.LocalizedJson)))
                .Select(x => (o: x.o, Name: x.t.Text("name", x.o.Name), Description: x.t.Paragraphs("description", x.o.Description)))
                .Select(x => new ItemEnhancementOptionDto(
                    x.o.Index,
                    x.Name,
                    x.Description,
                    x.o.Prerequisites.MinLevel,
                    x.o.Prerequisites.Options,
                    (x.o.Prerequisites.MinLevel ?? 0) <= grant.ClassLevel,
                    ItemEffectsDto.From(x.o.ItemEffects!)))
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
        var resolved = await texts.GetAsync(cancellationToken);
        var template = InventoryView.TemplateOf(templates, item.TemplateId);
        var itemName = template is not null && effective.Name == template.Name ? resolved.Name(template.Source, template.LocalizedJson, template.Name) : effective.Name;
        var featureName = grant is null ? string.Empty : FeatureName(grant, resolved);
        if (cleaned.Count > 0 && ItemEffects.KindOf(effective) is null)
        {
            throw AppException.Validation("options", string.Format(Strings.ItemNotEnhanceable, itemName));
        }

        var definitions = (await catalog.ListOptionsByIndexAsync(cleaned, cancellationToken)).ToDictionary(o => o.Index, StringComparer.Ordinal);
        for (var i = 0; i < cleaned.Count; i++)
        {
            var field = $"options[{i}]";
            if (!definitions.TryGetValue(cleaned[i], out var option) || option.ItemEffects is not { } effects)
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementUnknown, cleaned[i]));
            }

            var optionName = resolved.Name(option.Source, option.LocalizedJson, option.Name);
            if (!effects.AppliesToItem(effective))
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementNotApplicable, optionName, itemName));
            }

            if (grant is null)
            {
                continue;
            }

            if (!grant.Rule.OptionSets.Contains(option.SetId, StringComparer.Ordinal))
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementNotInSet, optionName, featureName));
            }

            if (option.Prerequisites.MinLevel is { } minLevel && minLevel > grant.ClassLevel)
            {
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementLevelRequired, optionName, minLevel, featureName));
            }

            if (option.Prerequisites.Options.FirstOrDefault(required => !cleaned.Contains(required, StringComparer.Ordinal)) is { } missing)
            {
                var required = (await catalog.ListOptionsByIndexAsync([missing], cancellationToken)).FirstOrDefault();
                throw AppException.Validation(field, string.Format(Strings.ItemEnhancementPrerequisite, optionName, required is null ? missing : resolved.Name(required.Source, required.LocalizedJson, required.Name)));
            }
        }

        if (grant is not null && cleaned.Count > grant.MaxPerItem)
        {
            throw AppException.Validation("options", string.Format(Strings.ItemEnhancementMaxPerItem, featureName, grant.MaxPerItem));
        }

        return (cleaned, effective.Name);
    }

    private static string FeatureName(ItemEnhancementGrant grant, ContentTexts texts) =>
        texts.Name(grant.Feature.Source, grant.Feature.LocalizedJson, grant.Feature.Name);
}
