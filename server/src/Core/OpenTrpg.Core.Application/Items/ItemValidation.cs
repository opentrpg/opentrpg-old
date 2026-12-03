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
        RuleFor(x => x.Description).Must(d => ItemRules.IsValidList(d, ItemLimits.DescriptionEntryMaxLength))
            .WithMessage(_ => ItemRules.ListMessage(Strings.ItemDescriptionListTooLong, ItemLimits.DescriptionEntryMaxLength));
        RuleFor(x => x.Weight).InclusiveBetween(0m, ItemLimits.MaxWeightLb)
            .WithMessage(_ => string.Format(Strings.ItemWeightOutOfRange, ItemLimits.MaxWeightLb));
        When(x => x.System is not null, () =>
        {
            RuleFor(x => x.System!.Rarity).Must(EnumNames.IsValid<ItemRarity>).When(x => x.System!.Rarity is not null).WithMessage(_ => ItemRules.RarityMessage)
                .OverridePropertyName("system.rarity");
            RuleFor(x => x.System!.Damage!.Dice).MaximumLength(ItemLimits.DiceMaxLength).When(x => x.System!.Damage is not null)
                .WithMessage(_ => string.Format(Strings.ItemDamageDiceTooLong, ItemLimits.DiceMaxLength)).OverridePropertyName("system.damage.dice");
            RuleFor(x => x.System!.Damage!.Versatile).MaximumLength(ItemLimits.DiceMaxLength).When(x => x.System!.Damage is not null)
                .WithMessage(_ => string.Format(Strings.ItemVersatileDiceTooLong, ItemLimits.DiceMaxLength)).OverridePropertyName("system.damage.versatile");
            RuleFor(x => x.System!.Damage!.Type).MaximumLength(ItemLimits.DamageTypeMaxLength).When(x => x.System!.Damage is not null)
                .WithMessage(_ => string.Format(Strings.ItemDamageTypeTooLong, ItemLimits.DamageTypeMaxLength)).OverridePropertyName("system.damage.type");
            RuleFor(x => x.System!.Properties).Must(p => ItemRules.IsValidList(p, ItemLimits.PropertyMaxLength))
                .WithMessage(_ => ItemRules.ListMessage(Strings.ItemPropertiesListTooLong, ItemLimits.PropertyMaxLength)).OverridePropertyName("system.properties");
            RuleFor(x => x.System!.Effects).Must(e => ItemRules.IsValidList(e, ItemLimits.EffectMaxLength))
                .WithMessage(_ => ItemRules.ListMessage(Strings.ItemEffectsListTooLong, ItemLimits.EffectMaxLength)).OverridePropertyName("system.effects");
            RuleFor(x => x.System!.Range!.Normal).InclusiveBetween(0, ItemLimits.MaxRange).When(x => x.System!.Range is not null)
                .WithMessage(_ => string.Format(Strings.ItemRangeOutOfRange, ItemLimits.MaxRange)).OverridePropertyName("system.range.normal");
            RuleFor(x => x.System!.Range!.Long).InclusiveBetween(0, ItemLimits.MaxRange).When(x => x.System!.Range is not null)
                .WithMessage(_ => string.Format(Strings.ItemRangeOutOfRange, ItemLimits.MaxRange)).OverridePropertyName("system.range.long");
            RuleFor(x => x.System!.Armor!.Base).InclusiveBetween(0, ItemLimits.MaxArmorClass).When(x => x.System!.Armor is not null)
                .WithMessage(_ => string.Format(Strings.ItemArmorClassOutOfRange, ItemLimits.MaxArmorClass)).OverridePropertyName("system.armor.base");
            RuleFor(x => x.System!.Armor!.MaxDex).InclusiveBetween(0, ItemLimits.MaxDexBonus).When(x => x.System!.Armor is not null)
                .WithMessage(_ => string.Format(Strings.ItemMaxDexOutOfRange, ItemLimits.MaxDexBonus)).OverridePropertyName("system.armor.maxDex");
            RuleFor(x => x.System!.Armor!.StrengthMinimum).InclusiveBetween(0, ItemLimits.MaxStrengthMinimum).When(x => x.System!.Armor is not null)
                .WithMessage(_ => string.Format(Strings.ItemStrengthMinimumOutOfRange, ItemLimits.MaxStrengthMinimum)).OverridePropertyName("system.armor.strengthMinimum");
            RuleFor(x => x.System!.AttackBonus).InclusiveBetween(ItemLimits.MinBonus, ItemLimits.MaxBonus)
                .WithMessage(_ => string.Format(Strings.ItemAttackBonusOutOfRange, ItemLimits.MinBonus, ItemLimits.MaxBonus)).OverridePropertyName("system.attackBonus");
            RuleFor(x => x.System!.DamageBonus).InclusiveBetween(ItemLimits.MinBonus, ItemLimits.MaxBonus)
                .WithMessage(_ => string.Format(Strings.ItemDamageBonusOutOfRange, ItemLimits.MinBonus, ItemLimits.MaxBonus)).OverridePropertyName("system.damageBonus");
            RuleFor(x => x.System!.Modifiers).Must(ItemRules.IsValidModifierCount).WithMessage(_ => ItemModifier.TooManyMessage).OverridePropertyName("system.modifiers");
            RuleForEach(x => x.System!.Modifiers).NotNull().WithMessage(_ => ItemRules.NullModifierMessage).SetValidator(new ItemModifierDtoValidator())
                .OverridePropertyName("system.modifiers");
        });
    }
}
