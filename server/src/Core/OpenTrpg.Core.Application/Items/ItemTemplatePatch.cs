using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

public sealed record ItemTemplatePatch
{
    public Optional<string?> Name { get; init; }

    public Optional<string?> Category { get; init; }

    public Optional<string?> Subcategory { get; init; }

    public Optional<string?> Rarity { get; init; }

    public Optional<bool?> RequiresAttunement { get; init; }

    public Optional<int?> CostCp { get; init; }

    public Optional<decimal?> WeightLb { get; init; }

    public Optional<string?> DamageDice { get; init; }

    public Optional<string?> DamageType { get; init; }

    public Optional<string?> VersatileDice { get; init; }

    public Optional<IReadOnlyList<string>?> Properties { get; init; }

    public Optional<int?> RangeNormal { get; init; }

    public Optional<int?> RangeLong { get; init; }

    public Optional<int?> ArmorClassBase { get; init; }

    public Optional<bool?> AddDexModifier { get; init; }

    public Optional<int?> MaxDexBonus { get; init; }

    public Optional<int?> StrengthMinimum { get; init; }

    public Optional<bool?> StealthDisadvantage { get; init; }

    public Optional<IReadOnlyList<string>?> Description { get; init; }

    public Optional<IReadOnlyList<string>?> Effects { get; init; }

    public Optional<IReadOnlyList<ItemModifierDto>?> Modifiers { get; init; }

    public ItemTemplateInput ApplyTo(ItemTemplateInput current) => current with
    {
        Name = Name.IsSet ? Name.Value ?? string.Empty : current.Name,
        Category = Category.IsSet ? Category.Value ?? string.Empty : current.Category,
        Subcategory = Pick(Subcategory, current.Subcategory),
        Rarity = Pick(Rarity, current.Rarity),
        RequiresAttunement = RequiresAttunement.IsSet ? RequiresAttunement.Value ?? false : current.RequiresAttunement,
        CostCp = Pick(CostCp, current.CostCp),
        WeightLb = Pick(WeightLb, current.WeightLb),
        DamageDice = Pick(DamageDice, current.DamageDice),
        DamageType = Pick(DamageType, current.DamageType),
        VersatileDice = Pick(VersatileDice, current.VersatileDice),
        Properties = Pick(Properties, current.Properties),
        RangeNormal = Pick(RangeNormal, current.RangeNormal),
        RangeLong = Pick(RangeLong, current.RangeLong),
        ArmorClassBase = Pick(ArmorClassBase, current.ArmorClassBase),
        AddDexModifier = Pick(AddDexModifier, current.AddDexModifier),
        MaxDexBonus = Pick(MaxDexBonus, current.MaxDexBonus),
        StrengthMinimum = Pick(StrengthMinimum, current.StrengthMinimum),
        StealthDisadvantage = StealthDisadvantage.IsSet ? StealthDisadvantage.Value ?? false : current.StealthDisadvantage,
        Description = Pick(Description, current.Description),
        Effects = Pick(Effects, current.Effects),
        Modifiers = Pick(Modifiers, current.Modifiers),
    };

    private static T Pick<T>(Optional<T> value, T current) => value.IsSet ? value.Value : current;
}
