using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using Limits = OpenTrpg.Systems.Dnd5e.Domain.Items.Dnd5eItemLimits;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public sealed class ItemSystemOverridesDtoValidator : AbstractValidator<ItemSystemOverridesDto>
{
    public ItemSystemOverridesDtoValidator()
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
        RuleFor(x => x.AttackBonus).InclusiveBetween(Limits.MinBonus, Limits.MaxBonus)
            .WithMessage(_ => string.Format(Strings.ItemAttackBonusOutOfRange, Limits.MinBonus, Limits.MaxBonus)).OverridePropertyName("system.attackBonus");
        RuleFor(x => x.DamageBonus).InclusiveBetween(Limits.MinBonus, Limits.MaxBonus)
            .WithMessage(_ => string.Format(Strings.ItemDamageBonusOutOfRange, Limits.MinBonus, Limits.MaxBonus)).OverridePropertyName("system.damageBonus");
        RuleFor(x => x.Modifiers).Must(ItemSystemRules.IsValidModifierCount).WithMessage(_ => ItemModifier.TooManyMessage).OverridePropertyName("system.modifiers");
        RuleForEach(x => x.Modifiers).NotNull().WithMessage(_ => Strings.ItemModifierNull).SetValidator(new ItemModifierDtoValidator())
            .OverridePropertyName("system.modifiers");
    }
}
