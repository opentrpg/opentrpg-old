using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public const int MaxFixedGoldCp = 10_000_000;

    private readonly List<(string Path, string Index, bool Tool)> _itemReferences = [];

    private string ParseStartingEquipment(string path, PackStartingEquipmentJson equipment, bool allowGold = false)
    {
        StartingGold? gold = null;
        if (equipment.Gold is { ValueKind: not JsonValueKind.Null } goldJson)
        {
            if (!allowGold)
            {
                AddError($"{path}.gold", Strings.PackAlternateWealthClassesOnly);
            }
            else if (goldJson.ValueKind != JsonValueKind.Object
                     || !goldJson.TryGetProperty("dice", out var dice) || dice.ValueKind != JsonValueKind.String
                     || !HeightWeightTable.IsValidModifier(dice.GetString() ?? string.Empty) || !(dice.GetString() ?? string.Empty).Contains('d', StringComparison.Ordinal)
                     || !goldJson.TryGetProperty("multiplier", out var multiplier) || !multiplier.TryGetInt32(out var factor) || factor is < 1 or > 1000)
            {
                AddError($"{path}.gold", Strings.PackAlternateWealthFormat);
            }
            else
            {
                gold = new StartingGold(dice.GetString()!, factor);
            }
        }

        var fixedItems = StartingItems($"{path}.fixed", equipment.Fixed);
        var choices = new List<StartingEquipmentChoice>();
        ForEach($"{path}.choices", equipment.Choices, (choicePath, choice) =>
        {
            var options = new List<StartingEquipmentOption>();
            if (choice.Options is not { Count: > 0 })
            {
                AddError($"{choicePath}.options", Strings.PackNeedsOptionOne);
            }

            ForEach($"{choicePath}.options", choice.Options, (optionPath, option) =>
            {
                var label = RequiredText($"{optionPath}.label", option.Label, NameMaxLength);
                var items = StartingItems($"{optionPath}.items", option.Items);
                var categories = new List<StartingCategoryPick>();
                if (option.Category is not null || option.CategoryChoose is not null)
                {
                    if (CategoryPick($"{optionPath}.category", $"{optionPath}.categoryChoose", option.Category, option.CategoryChoose, option.ProficientOnly) is { } pick)
                    {
                        categories.Add(pick);
                    }
                }
                else if (option.ProficientOnly is not null)
                {
                    AddError($"{optionPath}.proficientOnly", Strings.PackOnlyWithCategory);
                }

                ForEach($"{optionPath}.categories", option.Categories, (pickPath, pick) =>
                {
                    if (CategoryPick($"{pickPath}.category", $"{pickPath}.choose", pick.Category, pick.Choose, pick.ProficientOnly) is { } valid)
                    {
                        categories.Add(valid);
                    }
                });

                if (option.Items is not { Count: > 0 } && option.Category is null && option.Categories is not { Count: > 0 })
                {
                    AddError(optionPath, Strings.PackOptionNeedsItemsOrCategory);
                }

                options.Add(new StartingEquipmentOption(label, items, categories) { Localized = Nested(optionPath, option, option.Localized) });
            });

            var choose = OptionalInt($"{choicePath}.choose", choice.Choose, 1, Math.Max(1, options.Count)) ?? 1;
            var description = OptionalText($"{choicePath}.description", choice.Description, LongTextMaxLength, TextKind.Rich);
            choices.Add(new StartingEquipmentChoice(
                description,
                choose,
                options)
            {
                Localized = Nested(choicePath, choice, choice.Localized),
            });
        });

        var fixedGold = OptionalInt($"{path}.fixedGoldCp", equipment.FixedGoldCp, 0, MaxFixedGoldCp);
        return new StartingEquipment(fixedItems, choices, gold, fixedGold is > 0 ? fixedGold : null).ToJson();
    }

    private List<StartingItem> StartingItems(string path, List<PackStartingItemJson?>? items)
    {
        var result = new List<StartingItem>();
        ForEach(path, items, (itemPath, item) =>
        {
            var index = RequiredText($"{itemPath}.item", item.Item, IndexMaxLength);
            var quantity = OptionalInt($"{itemPath}.quantity", item.Quantity, 1, Domain.Catalog.StartingEquipment.MaxQuantity) ?? 1;
            if (index.Length == 0)
            {
                return;
            }

            _itemReferences.Add(($"{itemPath}.item", index, false));
            var name = NullableText($"{itemPath}.name", item.Name, NameMaxLength);
            result.Add(new StartingItem(index, quantity, name, _itemContents.GetValueOrDefault(index)) { Localized = Nested(itemPath, item, item.Localized) });
        });
        return result;
    }

    private StartingCategoryPick? CategoryPick(string categoryPath, string choosePath, string? category, int? choose, bool? proficientOnly)
    {
        var index = RequiredText(categoryPath, category, IndexMaxLength);
        var count = OptionalInt(choosePath, choose, 1, Domain.Catalog.StartingEquipment.MaxChoose) ?? 1;
        if (index.Length == 0)
        {
            return null;
        }

        if (!_equipmentCategories.Contains(index))
        {
            AddError(categoryPath, string.Format(Strings.PackEquipmentCategoryUnknown, index));
            return null;
        }

        return new StartingCategoryPick(index, count, proficientOnly ?? false);
    }

    private void ToolReference(string path, string index) => _itemReferences.Add((path, index, true));

    private void CheckStartingEquipmentReferences(ContentPackRows rows)
    {
        var packItems = rows.Items.Select(i => i.Index).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index, tool) in _itemReferences)
        {
            if (!packItems.Contains(index) && _context.SrdItems?.Contains(index) != true)
            {
                AddError(path, tool
                    ? string.Format(Strings.PackToolNotAnItem, index)
                    : string.Format(Strings.PackItemNotFoundSrdPack, index));
            }
        }
    }
}
