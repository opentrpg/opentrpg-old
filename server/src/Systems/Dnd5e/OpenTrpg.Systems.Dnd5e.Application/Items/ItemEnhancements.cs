using System.Text.Json;
using FluentValidation;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Application.Items;

public static class ItemEnhancementEffects
{
    public static IReadOnlyList<AppliedEnhancement> Applied(IEnumerable<string> indexes, Func<string, OptionDefinition?> option, Func<OptionDefinition, string>? name = null) =>
        indexes
            .Select(option)
            .OfType<OptionDefinition>()
            .Where(o => o.ItemEffects is not null)
            .Select(o => new AppliedEnhancement(o.Index, name?.Invoke(o) ?? o.Name, o.ItemEffects!, ItemModifiersOf(o)))
            .ToList();

    public static IReadOnlyList<ItemModifier> ItemModifiersOf(OptionDefinition option) =>
        option.Modifiers
            .Where(m => ItemModifier.IsItemKind(m.Kind) && m.Formula is null && m.Condition is null)
            .Select(m => new ItemModifier(m.Kind, m.Target, m.Value))
            .ToList();

    public static Func<CharacterItem, IReadOnlyList<AppliedEnhancement>> For(Dnd5eCharacter character, Func<string, OptionDefinition?> option, Func<OptionDefinition, string>? name = null)
    {
        var stored = character.ItemEnhancements;
        return item => stored.TryGetValue(item.Id, out var indexes) ? Applied(indexes, option, name) : [];
    }
}

public sealed record ItemEffectsDto(
    IReadOnlyList<string> AppliesTo,
    int AttackBonus,
    int DamageBonus,
    int ArmorClassBonus,
    IReadOnlyList<string> AddProperties,
    int DamageStep,
    string? DamageType)
{
    public static ItemEffectsDto From(ItemEffects effects) => new(
        effects.AppliesTo, effects.AttackBonus, effects.DamageBonus, effects.ArmorClassBonus, effects.AddProperties, effects.DamageStep, effects.DamageType);
}

public sealed record ItemEnhancementOptionDto(
    string Index,
    string Name,
    IReadOnlyList<string> Description,
    int? MinLevel,
    IReadOnlyList<string> RequiresOptions,
    bool Available,
    ItemEffectsDto Effects);

public sealed record ItemEnhancementFeatureDto(
    string FeatureIndex,
    string FeatureName,
    string ClassIndex,
    int ClassLevel,
    int MaxPerItem,
    IReadOnlyList<ItemEnhancementOptionDto> Options);

public sealed record AppliedEnhancementDto(string Index, string Name);

public sealed record CharacterItemEnhancementDto(
    Guid ItemId,
    string ItemName,
    IReadOnlyList<AppliedEnhancementDto> Options,
    string? DamageDice,
    string? DamageType,
    IReadOnlyList<string> Properties,
    IReadOnlyDictionary<string, ValueBreakdownDto> Breakdowns)
{
    public static CharacterItemEnhancementDto From(Guid itemId, EnhancedItem enhanced)
    {
        var breakdowns = new Dictionary<string, ValueBreakdownDto>(StringComparer.Ordinal);
        foreach (var (key, kind) in new[] { ("attack", ItemModifierKind.AttackBonus), ("damage", ItemModifierKind.DamageBonus), ("armorClass", ItemModifierKind.ArmorClassBonus) })
        {
            var parts = enhanced.Bonuses.Where(b => b.Modifier.Kind == kind && b.Modifier.Target is null)
                .Select(b => new BreakdownPartDto(BreakdownSources.Item, b.Label, b.Modifier.Value))
                .ToList();
            if (parts.Count > 0)
            {
                breakdowns[key] = new ValueBreakdownDto(parts.Sum(p => p.Value), parts);
            }
        }

        return new CharacterItemEnhancementDto(
            itemId,
            enhanced.Item.Name,
            enhanced.Enhancements.Select(e => new AppliedEnhancementDto(e.Index, e.Name)).ToList(),
            enhanced.Item.Dnd5e.DamageDice,
            enhanced.Item.Dnd5e.DamageType,
            enhanced.Item.Dnd5e.Properties,
            breakdowns);
    }
}

public sealed record CharacterGraftDto(Guid ItemId, string Name, string Slot, bool Equipped);

public sealed record SetItemEnhancementsRequest(IReadOnlyList<string>? Options);

public sealed class SetItemEnhancementsRequestValidator : AbstractValidator<SetItemEnhancementsRequest>
{
    public const int MaxOptions = ItemEnhancementRule.MaxPerItemLimit;

    public SetItemEnhancementsRequestValidator()
    {
        RuleFor(x => x.Options).NotNull().WithMessage(_ => Strings.ItemEnhancementOptionsRequired);
        RuleFor(x => x.Options!.Count).LessThanOrEqualTo(MaxOptions).When(x => x.Options is not null).OverridePropertyName("options")
            .WithMessage(_ => string.Format(Strings.ItemEnhancementMaxOptions, MaxOptions));
    }
}

public sealed record ItemEnhancementResult(CharacterDetailDto? Character, ChangeRequestDto? ChangeRequest);

public sealed record ItemEnhancementPayload(Guid ItemId, string ItemName, IReadOnlyList<string> Options)
{
    private static readonly JsonSerializerOptions Options_ = new(JsonSerializerDefaults.Web);

    public string ToJson() => JsonSerializer.Serialize(this, Options_);

    public static ItemEnhancementPayload? Parse(string json)
    {
        try
        {
            var payload = JsonSerializer.Deserialize<ItemEnhancementPayload>(json, Options_);
            return payload is { ItemId: var id, Options: not null } && id != Guid.Empty ? payload : null;
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
