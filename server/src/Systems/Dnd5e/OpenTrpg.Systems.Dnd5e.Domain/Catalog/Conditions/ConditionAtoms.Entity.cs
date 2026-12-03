using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record EntityOccupancyFacts(string EntityKey, EntityKind Kind, SeatRole Role);

public static partial class ConditionAtoms
{
    public const string EntityKey = "entity";
    public const string EntityKindKey = "entityKind";
    public const string SeatRoleKey = "seatRole";
    public const string AnyEntity = "Any";

    private static IEnumerable<ConditionAtom> EntityAtoms() =>
    [
        new(EntityKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomEntity,
            Parse = v => ConditionValues.IsIndex(v) || ConditionValues.Text(v) == AnyEntity
                ? ConditionAtomValue.Ok(v)
                : ConditionAtomValue.Fail(Strings.ConditionValueEntity),
            Evaluate = (v, c) => c.Sheet.Occupancy is { } seat && (ConditionValues.Text(v) == AnyEntity || seat.EntityKey == ConditionValues.Text(v)),
            Describe = (v, negated) => ConditionValues.Text(v) == AnyEntity
                ? negated ? Strings.ConditionTextNoEntity : Strings.ConditionTextAnyEntity
                : string.Format(negated ? Strings.ConditionTextNotInEntity : Strings.ConditionTextInEntity, ConditionValues.Text(v)),
            Schema = () => new JsonObject { ["anyOf"] = new JsonArray(new JsonObject { ["const"] = AnyEntity }, ConditionValues.IndexSchema()) },
        },
        new(EntityKindKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomEntityKind,
            Parse = ConditionValues.Named<EntityKind>,
            Evaluate = (v, c) => c.Sheet.Occupancy is { } seat && ConditionValues.Is(v, seat.Kind),
            Describe = (v, negated) => string.Format(negated ? Strings.ConditionTextNotEntityKind : Strings.ConditionTextEntityKind, KindText(v)),
            Schema = ConditionValues.EnumSchema<EntityKind>,
            Values = () => ConditionValues.Labels<EntityKind>(k => k == EntityKind.Vehicle ? Strings.ConditionValueVehicle : Strings.ConditionValueForm),
        },
        new(SeatRoleKey, ConditionScope.Sheet)
        {
            Label = () => Strings.ConditionAtomSeatRole,
            Parse = ConditionValues.Named<SeatRole>,
            Evaluate = (v, c) => c.Sheet.Occupancy is { } seat && ConditionValues.Is(v, seat.Role),
            Describe = (v, negated) => ConditionValues.Is(v, SeatRole.Pilot)
                ? negated ? Strings.ConditionTextNotPiloting : Strings.ConditionTextPiloting
                : negated ? Strings.ConditionTextNotPassenger : Strings.ConditionTextPassenger,
            Schema = ConditionValues.EnumSchema<SeatRole>,
            Values = () => ConditionValues.Labels<SeatRole>(r => r == SeatRole.Pilot ? Strings.ConditionValuePilot : Strings.ConditionValuePassenger),
        },
    ];

    private static string KindText(JsonElement value) =>
        ConditionValues.Is(value, EntityKind.Vehicle) ? Strings.ConditionTextKindVehicle : Strings.ConditionTextKindForm;
}
