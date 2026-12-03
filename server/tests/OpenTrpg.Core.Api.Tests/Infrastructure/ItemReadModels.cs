using System.Text.Json;
using OpenTrpg.Core.Application.Items;

namespace OpenTrpg.Core.Api.Tests;

public static class ItemReadModels
{
    extension(ItemSummaryDto i)
    {
        public string? Rarity => i.System.Rarity;
        public bool RequiresAttunement => i.System.RequiresAttunement;
        public int? CostCp => i.Cost;
        public decimal? WeightLb => i.Weight;
    }

    extension(ItemDetailDto i)
    {
        public string? Rarity => i.System.Rarity;
        public bool RequiresAttunement => i.System.RequiresAttunement;
        public int? CostCp => i.Cost;
        public decimal? WeightLb => i.Weight;
        public string? DamageDice => i.System.Damage?.Dice;
        public string? DamageType => i.System.Damage?.Type;
        public string? VersatileDice => i.System.Damage?.Versatile;
        public IReadOnlyList<string> Properties => i.System.Properties ?? [];
        public int? RangeNormal => i.System.Range?.Normal;
        public int? RangeLong => i.System.Range?.Long;
        public int? ArmorClassBase => i.System.Armor?.Base;
        public bool? AddDexModifier => i.System.Armor?.AddDex;
        public int? StrengthMinimum => i.System.Armor?.StrengthMinimum;
        public bool StealthDisadvantage => i.System.Armor?.StealthDisadvantage ?? false;
        public IReadOnlyList<string> Effects => i.System.Effects ?? [];
        public IReadOnlyList<ItemModifierDto> Modifiers => i.System.Modifiers ?? [];
        public JsonElement? SystemData => i.System.Extra is { Count: > 0 } extra ? JsonSerializer.SerializeToElement(extra) : null;
    }

    extension(EffectiveItemDto e)
    {
        public DamageDto? Damage => e.System.Damage;
        public IReadOnlyList<ItemModifierDto> Modifiers => e.System.Modifiers;
        public IReadOnlyList<string> Properties => e.System.Properties;
    }

    extension(ItemOverridesDto o)
    {
        public IReadOnlyList<ItemModifierDto>? Modifiers => o.System?.Modifiers;
    }

    extension(CharacterItemDto c)
    {
        public bool Attuned => c.System.Attuned;
    }

    extension(InventoryDto v)
    {
        public int CopperPieces => v.Money;
        public decimal TotalWeightLb => v.TotalWeight;
        public int CarryCapacityLb => v.System.CarryCapacity;
        public int AttunedCount => v.System.AttunedCount;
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
