using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using Limits = OpenTrpg.Systems.Dnd5e.Domain.Items.Dnd5eItemLimits;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

internal static class ItemSystemRules
{
    public static string RarityMessage => string.Format(Strings.ItemRarityInvalid, EnumNames.Describe<ItemRarity>());

    public static bool IsValidList(IReadOnlyList<string>? values, int entryMaxLength) =>
        values is null || (values.Count <= Limits.MaxListEntries && values.All(v => v is null || v.Trim().Length <= entryMaxLength));

    public static string ListMessage(string template, int entryMaxLength) => string.Format(template, Limits.MaxListEntries, entryMaxLength);

    public static bool IsValidModifierCount(IReadOnlyList<ItemModifierDto>? modifiers) => modifiers is null || modifiers.Count <= Limits.MaxModifiers;

    public static string DiceMessage => string.Format(Strings.ItemDamageDiceTooLong, Limits.DiceMaxLength);

    public static string VersatileMessage => string.Format(Strings.ItemVersatileDiceTooLong, Limits.DiceMaxLength);

    public static string DamageTypeMessage => string.Format(Strings.ItemDamageTypeTooLong, Limits.DamageTypeMaxLength);

    public static string PropertiesMessage => ListMessage(Strings.ItemPropertiesListTooLong, Limits.PropertyMaxLength);

    public static string EffectsMessage => ListMessage(Strings.ItemEffectsListTooLong, Limits.EffectMaxLength);

    public static string RangeMessage => string.Format(Strings.ItemRangeOutOfRange, Limits.MaxRange);

    public static string ArmorClassMessage => string.Format(Strings.ItemArmorClassOutOfRange, Limits.MaxArmorClass);

    public static string MaxDexMessage => string.Format(Strings.ItemMaxDexOutOfRange, Limits.MaxDexBonus);

    public static string StrengthMessage => string.Format(Strings.ItemStrengthMinimumOutOfRange, Limits.MaxStrengthMinimum);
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

public sealed class ItemSystemDtoValidator : AbstractValidator<ItemSystemDto>
{
    public ItemSystemDtoValidator()
    {
        RuleFor(x => x.Rarity).Must(EnumNames.IsValid<ItemRarity>).When(x => x.Rarity is not null).WithMessage(_ => ItemSystemRules.RarityMessage)
            .OverridePropertyName("system.rarity");
        RuleFor(x => x.Damage!.Dice).MaximumLength(Limits.DiceMaxLength).When(x => x.Damage is not null)
            .WithMessage(_ => ItemSystemRules.DiceMessage).OverridePropertyName("system.damage.dice");
        RuleFor(x => x.Damage!.Versatile).MaximumLength(Limits.DiceMaxLength).When(x => x.Damage is not null)
            .WithMessage(_ => ItemSystemRules.VersatileMessage).OverridePropertyName("system.damage.versatile");
        RuleFor(x => x.Damage!.Type).MaximumLength(Limits.DamageTypeMaxLength).When(x => x.Damage is not null)
            .WithMessage(_ => ItemSystemRules.DamageTypeMessage).OverridePropertyName("system.damage.type");
        RuleFor(x => x.Properties).Must(p => ItemSystemRules.IsValidList(p, Limits.PropertyMaxLength))
            .WithMessage(_ => ItemSystemRules.PropertiesMessage).OverridePropertyName("system.properties");
        RuleFor(x => x.Effects).Must(e => ItemSystemRules.IsValidList(e, Limits.EffectMaxLength))
            .WithMessage(_ => ItemSystemRules.EffectsMessage).OverridePropertyName("system.effects");
        RuleFor(x => x.Range!.Normal).InclusiveBetween(0, Limits.MaxRange).When(x => x.Range is not null)
            .WithMessage(_ => ItemSystemRules.RangeMessage).OverridePropertyName("system.range.normal");
        RuleFor(x => x.Range!.Long).InclusiveBetween(0, Limits.MaxRange).When(x => x.Range is not null)
            .WithMessage(_ => ItemSystemRules.RangeMessage).OverridePropertyName("system.range.long");
        RuleFor(x => x.Armor!.Base).InclusiveBetween(0, Limits.MaxArmorClass).When(x => x.Armor is not null)
            .WithMessage(_ => ItemSystemRules.ArmorClassMessage).OverridePropertyName("system.armor.base");
        RuleFor(x => x.Armor!.MaxDex).InclusiveBetween(0, Limits.MaxDexBonus).When(x => x.Armor is not null)
            .WithMessage(_ => ItemSystemRules.MaxDexMessage).OverridePropertyName("system.armor.maxDex");
        RuleFor(x => x.Armor!.StrengthMinimum).InclusiveBetween(0, Limits.MaxStrengthMinimum).When(x => x.Armor is not null)
            .WithMessage(_ => ItemSystemRules.StrengthMessage).OverridePropertyName("system.armor.strengthMinimum");
        RuleFor(x => x.Modifiers).Must(ItemSystemRules.IsValidModifierCount).WithMessage(_ => ItemModifier.TooManyMessage).OverridePropertyName("system.modifiers");
        RuleForEach(x => x.Modifiers).NotNull().WithMessage(_ => Strings.ItemModifierNull).SetValidator(new ItemModifierDtoValidator())
            .OverridePropertyName("system.modifiers");
    }
}
