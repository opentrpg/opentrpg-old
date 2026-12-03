using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Tools.SrdPack;

internal static partial class SrdDataset
{
    private static Dictionary<string, IReadOnlyList<StartingItem>> PackContentsOf(IEnumerable<EquipmentJson> equipment) =>
        equipment
            .Where(e => e.Contents is { Count: > 0 })
            .ToDictionary(
                e => e.Index,
                e => (IReadOnlyList<StartingItem>)e.Contents!
                    .Where(c => c.Item?.Index is not null)
                    .Select(c => new StartingItem(c.Item!.Index!, Math.Max(1, c.Quantity ?? 1), c.Item.Name))
                    .ToList(),
                StringComparer.Ordinal);

    private static StartingEquipment StructuredStartingEquipment(
        List<StartingEquipmentJson>? fixedItems,
        List<EquipmentOptionJson>? options,
        StartingGold? gold,
        int? fixedGoldCp,
        IReadOnlyDictionary<string, IReadOnlyList<StartingItem>> contents)
    {
        StartingItem Item(ReferenceJson reference, int? quantity) =>
            new(reference.Index!, Math.Max(1, quantity ?? 1), reference.Name, contents.GetValueOrDefault(reference.Index!));

        var fixedList = (fixedItems ?? [])
            .Where(e => e.Equipment?.Index is not null)
            .Select(e => Item(e.Equipment!, e.Quantity))
            .ToList();

        var choices = new List<StartingEquipmentChoice>();
        foreach (var choice in options ?? [])
        {
            var mapped = new List<StartingEquipmentOption>();
            if (choice.From?.EquipmentCategory is { Index: not null } category)
            {
                var label = Label(choice.Desc) ?? category.Name ?? category.Index;
                mapped.Add(new StartingEquipmentOption(label, [], [new StartingCategoryPick(category.Index, Math.Max(1, choice.Choose ?? 1))]));
                choices.Add(new StartingEquipmentChoice(choice.Desc ?? label, 1, mapped));
                continue;
            }

            foreach (var option in choice.From?.Options ?? [])
            {
                var items = new List<StartingItem>();
                var categories = new List<StartingCategoryPick>();
                var labels = new List<string>();
                Collect(option, items, categories, labels, Item);
                if (items.Count + categories.Count == 0)
                {
                    continue;
                }

                var optionLabel = string.Join(", ", labels);
                if (option.Prerequisites is { Count: > 0 })
                {
                    optionLabel += " (if proficient)";
                }

                mapped.Add(new StartingEquipmentOption(optionLabel, items, categories));
            }

            if (mapped.Count > 0)
            {
                choices.Add(new StartingEquipmentChoice(
                    choice.Desc ?? string.Join(" or ", mapped.Select(o => o.Label)),
                    Math.Clamp(choice.Choose ?? 1, 1, mapped.Count),
                    mapped));
            }
        }

        return new StartingEquipment(fixedList, choices, gold, fixedGoldCp is > 0 ? fixedGoldCp : null);
    }

    private static void Collect(
        EquipmentOptionItemJson option,
        List<StartingItem> items,
        List<StartingCategoryPick> categories,
        List<string> labels,
        Func<ReferenceJson, int?, StartingItem> item)
    {
        switch (option.OptionType)
        {
            case "counted_reference" when option.Of?.Index is not null:
                var counted = item(option.Of, option.Count);
                items.Add(counted);
                labels.Add(counted.Quantity > 1 ? $"{counted.Quantity} {Plural(counted.Name ?? counted.Item)}" : counted.Name ?? counted.Item);
                break;
            case "multiple":
                foreach (var part in option.Items ?? [])
                {
                    Collect(part, items, categories, labels, item);
                }

                break;
            case "choice" when option.Choice?.From?.EquipmentCategory is { Index: not null } category:
                categories.Add(new StartingCategoryPick(category.Index, Math.Max(1, option.Choice.Choose ?? 1)));
                labels.Add(Label(option.Choice.Desc) ?? category.Name ?? category.Index);
                break;
        }
    }

    private static string? Label(string? description)
    {
        var text = description?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            return null;
        }

        foreach (var article in (string[])["a ", "an "])
        {
            if (text.StartsWith(article, StringComparison.OrdinalIgnoreCase) && text.Length > article.Length)
            {
                text = text[article.Length..];
                break;
            }
        }

        return char.ToUpperInvariant(text[0]) + text[1..];
    }

    private static string Plural(string name) => name.EndsWith('s') ? name : name + "s";

    private static string StartingEquipment(List<StartingEquipmentJson>? fixedItems, List<EquipmentOptionJson>? options, CostJson? gold)
    {
        var lines = new List<string>();
        lines.AddRange((fixedItems ?? []).Select(e => Counted(e.Equipment?.Name, e.Quantity)));
        foreach (var option in options ?? [])
        {
            if (!string.IsNullOrWhiteSpace(option.Desc))
            {
                lines.Add(option.Desc);
            }
            else if (option.From?.EquipmentCategory?.Name is { } categoryName)
            {
                lines.Add(option.Choose is > 1 ? $"{option.Choose} of: {categoryName}" : $"One of: {categoryName}");
            }
        }

        if (gold?.Quantity is { } quantity)
        {
            lines.Add($"{quantity} {gold.Unit}");
        }

        return string.Join("\n", lines.Where(l => l.Length > 0));
    }

    private static string Counted(string? name, int? quantity) =>
        name is null ? string.Empty : quantity is > 1 ? $"{name} (x{quantity})" : name;

    private static string? Join(string? a, string? b) =>
        a is null && b is null ? null : string.Join(' ', new[] { a, b }.OfType<string>());
}
