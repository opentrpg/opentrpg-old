using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Common;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemTemplatePatch
{
    public Optional<string?> Name { get; init; }

    public Optional<string?> Category { get; init; }

    public Optional<string?> Subcategory { get; init; }

    public Optional<int?> Cost { get; init; }

    public Optional<decimal?> Weight { get; init; }

    public Optional<IReadOnlyList<string>?> Description { get; init; }

    public JsonObject? System { get; init; }

    public ItemTemplateInput ApplyTo(ItemTemplateInput current)
    {
        ArgumentNullException.ThrowIfNull(current);
        var system = current.System;
        if (System is { Count: > 0 })
        {
            var merged = JsonSerializer.SerializeToNode(current.System, JsonSerializerOptions.Web)!.AsObject();
            foreach (var (key, value) in System)
            {
                merged[key] = value?.DeepClone();
            }

            system = merged.Deserialize<ItemSystemDto>(JsonSerializerOptions.Web) ?? current.System;
        }

        return current with
        {
            Name = Name.IsSet ? Name.Value ?? string.Empty : current.Name,
            Category = Category.IsSet ? Category.Value ?? string.Empty : current.Category,
            Subcategory = Pick(Subcategory, current.Subcategory),
            Cost = Pick(Cost, current.Cost),
            Weight = Pick(Weight, current.Weight),
            Description = Pick(Description, current.Description),
            System = system,
        };
    }

    private static T Pick<T>(Optional<T> value, T current) => value.IsSet ? value.Value : current;
}
