using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Systems.Dnd5e.Application.Items;

namespace OpenTrpg.Core.Api.Tests;

public static class ItemReadModels
{
    private static readonly HashSet<string> RuleKeys = ["rarity", "requiresAttunement", "damage", "properties", "range", "armor", "effects", "modifiers"];

    private static ItemSystemDto Rules(JsonObject system) => system.Deserialize<ItemSystemDto>(JsonSerializerOptions.Web)!;

    extension(ItemSummaryDto i)
    {
        public string? Rarity => Rules(i.System).Rarity;
        public bool RequiresAttunement => Rules(i.System).RequiresAttunement;
        public int? CostCp => i.Cost;
        public decimal? WeightLb => i.Weight;
    }

    extension(ItemDetailDto i)
    {
        public string? Rarity => Rules(i.System).Rarity;
        public bool RequiresAttunement => Rules(i.System).RequiresAttunement;
        public int? CostCp => i.Cost;
        public decimal? WeightLb => i.Weight;
        public string? DamageDice => Rules(i.System).Damage?.Dice;
        public string? DamageType => Rules(i.System).Damage?.Type;
        public string? VersatileDice => Rules(i.System).Damage?.Versatile;
        public IReadOnlyList<string> Properties => Rules(i.System).Properties ?? [];
        public int? RangeNormal => Rules(i.System).Range?.Normal;
        public int? RangeLong => Rules(i.System).Range?.Long;
        public int? ArmorClassBase => Rules(i.System).Armor?.Base;
        public bool? AddDexModifier => Rules(i.System).Armor?.AddDex;
        public int? StrengthMinimum => Rules(i.System).Armor?.StrengthMinimum;
        public bool StealthDisadvantage => Rules(i.System).Armor?.StealthDisadvantage ?? false;
        public IReadOnlyList<string> Effects => Rules(i.System).Effects ?? [];
        public IReadOnlyList<ItemModifierDto> Modifiers => Rules(i.System).Modifiers ?? [];
        public JsonElement? SystemData => i.System.Where(p => !RuleKeys.Contains(p.Key)).ToList() is { Count: > 0 } extra
            ? JsonSerializer.SerializeToElement(new JsonObject(extra.Select(p => KeyValuePair.Create(p.Key, p.Value?.DeepClone()))))
            : null;
    }

    extension(EffectiveItemDto e)
    {
        public DamageDto? Damage => Rules(e.System).Damage;
        public IReadOnlyList<ItemModifierDto> Modifiers => Rules(e.System).Modifiers ?? [];
        public IReadOnlyList<string> Properties => Rules(e.System).Properties ?? [];
    }

    extension(ItemOverridesDto o)
    {
        public IReadOnlyList<ItemModifierDto>? Modifiers => o.System?.Deserialize<ItemSystemOverridesDto>(JsonSerializerOptions.Web)?.Modifiers;
    }

    extension(CharacterItemDto c)
    {
        public bool Attuned => c.System["attuned"]?.GetValue<bool>() ?? false;
    }

    extension(InventoryDto v)
    {
        public int CopperPieces => v.Money;
        public decimal TotalWeightLb => v.TotalWeight;
        public int CarryCapacityLb => v.System["carryCapacity"]!.GetValue<int>();
        public int AttunedCount => v.System["attunedCount"]!.GetValue<int>();
    }

    extension(PartyStashDto p)
    {
        public long CopperPieces => p.Money;
    }

    extension(TransactionDto t)
    {
        public int TotalCp => t.Total;
    }

    extension(ShopItemDto s)
    {
        public int PriceCp => s.Price;
    }
}
