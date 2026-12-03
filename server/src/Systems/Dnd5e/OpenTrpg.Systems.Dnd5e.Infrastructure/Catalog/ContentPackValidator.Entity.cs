using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int EntityMaxScore = 30;
    private const int EntityMaxFeet = 1000;

    private static readonly string[] EntitySenses = ["blindsight", "darkvision", "tremorsense", "truesight"];

    private static FormulaVocabulary EntityBlockVocabulary => FormulaVocabulary.Companion;

    private string? Entity(string path, PackEntityJson? entity, string ownerName)
    {
        if (entity is null)
        {
            return null;
        }

        var errors = _errors.Count;
        var key = Index($"{path}.key", "entities", entity.Key);
        var kindText = entity.Kind?.Trim();
        EntityKind? kind = kindText switch
        {
            "vehicle" => EntityKind.Vehicle,
            "form" => EntityKind.Form,
            _ => null,
        };
        if (kind is null)
        {
            AddError($"{path}.kind", OneOf("vehicle", "form"));
        }

        var name = NullableText($"{path}.name", entity.Name, CharacterEntity.NameMaxLength) ?? ownerName;
        var vehicle = kind == EntityKind.Vehicle;
        var types = new List<string>();
        ForEachText($"{path}.types", entity.Types, (typePath, value) =>
        {
            var type = value.ToLowerInvariant();
            if (!EntityControlValues.CreatureTypes.Contains(type))
            {
                AddError(typePath, OneOf([.. EntityControlValues.CreatureTypes]));
            }
            else if (!types.Contains(type))
            {
                types.Add(type);
            }
        });

        if (entity.StatBlock is null && (vehicle || entity.Forms?.CreatureIndexes is not { Count: > 0 }))
        {
            AddError($"{path}.statBlock", Strings.PackEntityStatBlockRequired);
        }

        var statBlock = EntityStatBlock($"{path}.statBlock", entity.StatBlock, vehicle);
        var seats = EntitySeats(path, entity, kind);
        var forms = EntityForms(path, entity.Forms, kind);
        OnlyFor(path, "whileInside", entity.WhileInside, kind == EntityKind.Form);
        OnlyFor(path, "sharedDamage", entity.SharedDamage, vehicle);
        OnlyFor(path, "control", entity.Control, vehicle);
        OnlyFor(path, "withoutPilot", entity.WithoutPilot, vehicle);
        OnlyFor(path, "repairs", entity.Repairs, vehicle);
        OnlyFor(path, "replacement", entity.Replacement, vehicle);
        OnlyFor(path, "slots", entity.Slots, vehicle);
        OnlyFor(path, "slotLimits", entity.SlotLimits, vehicle);
        OnlyFor(path, "changeWindow", entity.ChangeWindow, vehicle);
        var onZero = kind is null ? null : vehicle ? "inactive" : "revert";
        if (entity.OnZero is { } zero && onZero is not null && zero.Trim() != onZero)
        {
            AddError($"{path}.onZero", OneOf(onZero));
        }

        var rule = new EntityRule
        {
            Key = key ?? string.Empty,
            Kind = kind ?? EntityKind.Vehicle,
            Name = name,
            Localized = Nested(path, entity, entity.Localized),
            Types = types,
            StatBlock = statBlock,
            Seats = seats,
            SharedDamage = EntitySharedDamage($"{path}.sharedDamage", entity.SharedDamage, seats),
            Forms = forms,
            WhileInside = EntityInsideOf($"{path}.whileInside", entity.WhileInside),
            Control = EntityControl($"{path}.control", entity.Control),
            WithoutPilot = EntityWithoutPilot($"{path}.withoutPilot", entity.WithoutPilot),
            Repairs = EntityRepairs($"{path}.repairs", entity.Repairs),
            Replacement = EntityReplacement($"{path}.replacement", entity.Replacement),
            Slots = EntitySlotRows($"{path}.slots", entity.Slots),
            SlotLimits = EntitySlotLimits($"{path}.slotLimits", entity.SlotLimits),
            ChangeWindow = EntityChangeWindow($"{path}.changeWindow", entity.ChangeWindow),
        };
        return _errors.Count == errors && key is not null && kind is not null ? EntityRuleJson.ToJson(rule) : null;
    }

    private void OnlyFor(string path, string field, object? value, bool allowed)
    {
        if (value is not null && !allowed)
        {
            AddError($"{path}.{field}", Strings.PackEntityFieldNotForKind);
        }
    }

    private static string OneOf(params string[] values) => string.Format(Strings.PackEntityValueUnknown, string.Join(", ", values));
}
