using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Resources;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using FluentValidation;

namespace OpenTrpg.Core.Application.Items;

internal static class ItemRules
{
    public static string CategoryMessage => string.Format(Strings.ItemCategoryInvalid, EnumNames.Describe<ItemCategory>());
    public static string RarityMessage => string.Format(Strings.ItemRarityInvalid, EnumNames.Describe<ItemRarity>());

    public static bool IsValidList(IReadOnlyList<string>? values, int entryMaxLength) =>
        values is null || (values.Count <= ItemLimits.MaxListEntries && values.All(v => v is null || v.Trim().Length <= entryMaxLength));

    public static string ListMessage(string template, int entryMaxLength) =>
        string.Format(template, ItemLimits.MaxListEntries, entryMaxLength);

    public static string NullModifierMessage => Strings.ItemModifierNull;

    public static bool IsValidModifierCount(IReadOnlyList<ItemModifierDto>? modifiers) =>
        modifiers is null || modifiers.Count <= ItemLimits.MaxModifiers;
}

public sealed class ItemModifierDtoValidator : AbstractValidator<ItemModifierDto>
{
    public static string KindMessage => string.Format(Strings.ItemModifierKindInvalid, EnumNames.Describe<ItemModifierKind>());

    public ItemModifierDtoValidator()
    {
        RuleFor(x => x.Kind).Must(EnumNames.IsValid<ItemModifierKind>).WithMessage(_ => KindMessage);
        RuleFor(x => x)
            .Custom((modifier, context) =>
            {
                if (modifier.ToDomain().Validate() is { } error)
                {
                    context.AddFailure(nameof(ItemModifierDto.Value), error);
                }
            })
            .When(x => EnumNames.IsValid<ItemModifierKind>(x.Kind));
    }
}

public sealed class ItemOverridesDtoValidator : AbstractValidator<ItemOverridesDto>
{
    public ItemOverridesDtoValidator()
    {
        RuleFor(x => x.Name).Must(n => n is null || n.Trim().Length <= ItemLimits.NameMaxLength)
            .WithMessage(_ => string.Format(Strings.CharacterNameTooLong, ItemLimits.NameMaxLength));
        RuleFor(x => x.Category).Must(EnumNames.IsValid<ItemCategory>).When(x => x.Category is not null).WithMessage(_ => ItemRules.CategoryMessage);
        RuleFor(x => x.Rarity).Must(EnumNames.IsValid<ItemRarity>).When(x => x.Rarity is not null).WithMessage(_ => ItemRules.RarityMessage);
        RuleFor(x => x.DamageDice).MaximumLength(ItemLimits.DiceMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemDamageDiceTooLong, ItemLimits.DiceMaxLength));
        RuleFor(x => x.VersatileDice).MaximumLength(ItemLimits.DiceMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemVersatileDiceTooLong, ItemLimits.DiceMaxLength));
        RuleFor(x => x.DamageType).MaximumLength(ItemLimits.DamageTypeMaxLength)
            .WithMessage(_ => string.Format(Strings.ItemDamageTypeTooLong, ItemLimits.DamageTypeMaxLength));
        RuleFor(x => x.Description).Must(d => ItemRules.IsValidList(d, ItemLimits.DescriptionEntryMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemDescriptionListTooLong, ItemLimits.DescriptionEntryMaxLength));
        RuleFor(x => x.Properties).Must(p => ItemRules.IsValidList(p, ItemLimits.PropertyMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemPropertiesListTooLong, ItemLimits.PropertyMaxLength));
        RuleFor(x => x.Effects).Must(e => ItemRules.IsValidList(e, ItemLimits.EffectMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemEffectsListTooLong, ItemLimits.EffectMaxLength));
        RuleFor(x => x.RangeNormal).InclusiveBetween(0, ItemLimits.MaxRange).WithMessage(_ => string.Format(Strings.ItemRangeOutOfRange, ItemLimits.MaxRange));
        RuleFor(x => x.RangeLong).InclusiveBetween(0, ItemLimits.MaxRange).WithMessage(_ => string.Format(Strings.ItemRangeOutOfRange, ItemLimits.MaxRange));
        RuleFor(x => x.ArmorClassBase).InclusiveBetween(0, ItemLimits.MaxArmorClass)
            .WithMessage(_ => string.Format(Strings.ItemArmorClassOutOfRange, ItemLimits.MaxArmorClass));
        RuleFor(x => x.MaxDexBonus).InclusiveBetween(0, ItemLimits.MaxDexBonus)
            .WithMessage(_ => string.Format(Strings.ItemMaxDexOutOfRange, ItemLimits.MaxDexBonus));
        RuleFor(x => x.StrengthMinimum).InclusiveBetween(0, ItemLimits.MaxStrengthMinimum)
            .WithMessage(_ => string.Format(Strings.ItemStrengthMinimumOutOfRange, ItemLimits.MaxStrengthMinimum));
        RuleFor(x => x.WeightLb).InclusiveBetween(0m, ItemLimits.MaxWeightLb)
            .WithMessage(_ => string.Format(Strings.ItemWeightOutOfRange, ItemLimits.MaxWeightLb));
        RuleFor(x => x.AttackBonus).InclusiveBetween(ItemLimits.MinBonus, ItemLimits.MaxBonus)
            .WithMessage(_ => string.Format(Strings.ItemAttackBonusOutOfRange, ItemLimits.MinBonus, ItemLimits.MaxBonus));
        RuleFor(x => x.DamageBonus).InclusiveBetween(ItemLimits.MinBonus, ItemLimits.MaxBonus)
            .WithMessage(_ => string.Format(Strings.ItemDamageBonusOutOfRange, ItemLimits.MinBonus, ItemLimits.MaxBonus));
        RuleFor(x => x.Modifiers).Must(ItemRules.IsValidModifierCount).WithMessage(_ => ItemModifier.TooManyMessage);
        RuleForEach(x => x.Modifiers).NotNull().WithMessage(_ => ItemRules.NullModifierMessage).SetValidator(new ItemModifierDtoValidator());
    }
}
