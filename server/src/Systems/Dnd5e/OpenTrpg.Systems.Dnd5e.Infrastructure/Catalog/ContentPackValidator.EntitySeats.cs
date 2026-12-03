using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private const int EntityMaxSeatCount = 8;

    private List<EntitySeatRule> EntitySeats(string path, PackEntityJson entity, EntityKind? kind)
    {
        var seats = new List<EntitySeatRule>();
        if (kind == EntityKind.Form)
        {
            if (entity.Seats is not null)
            {
                AddError($"{path}.seats", Strings.PackEntityFormNoSeats);
            }

            return seats;
        }

        if (kind == EntityKind.Vehicle && entity.Seats is not { Count: > 0 })
        {
            AddError($"{path}.seats", Strings.PackEntitySeatsRequired);
        }

        SeatRows($"{path}.seats", entity.Seats, seats);
        return seats;
    }

    private void SeatRows(string path, List<PackEntitySeatJson?>? rows, List<EntitySeatRule> seats)
    {
        ForEach(path, rows, (seatPath, seat) =>
        {
            var key = Reference($"{seatPath}.key", seat.Key);
            if (key is null)
            {
                AddError($"{seatPath}.key", Strings.PackRequiredField);
            }
            else if (key == EntityRule.SelfSeat || seats.Any(s => s.Key == key))
            {
                AddError($"{seatPath}.key", string.Format(Strings.PackEntitySeatDuplicate, key));
            }

            var role = Role($"{seatPath}.role", seat.Role);
            var count = RequiredInt($"{seatPath}.count", seat.Count ?? 1, 1, EntityMaxSeatCount) ?? 1;
            if (role == SeatRole.Pilot && (count != 1 || seats.Any(s => s.Role == SeatRole.Pilot)))
            {
                AddError($"{seatPath}.role", Strings.PackEntityOnePilot);
            }

            var sizes = new List<string>();
            ForEachText($"{seatPath}.sizes", seat.Sizes, (sizePath, value) =>
            {
                if (CompanionRule.AllSizes.FirstOrDefault(s => string.Equals(s, value, StringComparison.OrdinalIgnoreCase)) is { } size)
                {
                    sizes.Add(size);
                }
                else
                {
                    AddError(sizePath, string.Format(Strings.PackSizeUnknown, string.Join(", ", CompanionRule.AllSizes)));
                }
            });
            var cover = seat.Cover?.Trim() ?? "none";
            if (cover is not ("none" or EntityRule.TotalCover))
            {
                AddError($"{seatPath}.cover", OneOf("none", EntityRule.TotalCover));
            }

            seats.Add(new EntitySeatRule
            {
                Key = key ?? string.Empty,
                Role = role ?? SeatRole.Passenger,
                Count = count,
                Sizes = [.. sizes.Distinct(StringComparer.Ordinal)],
                FromLevel = OptionalInt($"{seatPath}.fromLevel", seat.FromLevel, 1, MaxLevels),
                Enter = new EntitySeatMove { Cost = SeatCost($"{seatPath}.enter.cost", seat.Enter) },
                Exit = new EntitySeatMove { Cost = SeatCost($"{seatPath}.exit.cost", seat.Exit) },
                Cover = cover,
                WhileInside = EntityInsideOf($"{seatPath}.whileInside", seat.WhileInside),
            });
        });
    }

    private SeatRole? Role(string path, string? value)
    {
        switch (value?.Trim())
        {
            case "pilot":
                return SeatRole.Pilot;
            case "passenger":
                return SeatRole.Passenger;
            case null or "":
                AddError(path, Strings.PackRequiredField);
                return null;
            default:
                AddError(path, OneOf("pilot", "passenger"));
                return null;
        }
    }

    private string SeatCost(string path, PackEntityMoveJson? move)
    {
        var cost = move?.Cost?.Trim() ?? SeatCosts.None;
        if (!SeatCosts.All.Contains(cost))
        {
            AddError(path, OneOf([.. SeatCosts.All]));
            return SeatCosts.None;
        }

        return cost;
    }

    private List<EntitySharedDamageRule> EntitySharedDamage(string path, List<PackEntitySharedDamageJson?>? shares, List<EntitySeatRule> seats)
    {
        var result = new List<EntitySharedDamageRule>();
        ForEach(path, shares, (sharePath, share) =>
        {
            var role = Role($"{sharePath}.role", share.Role);
            if (role is { } r && seats.Count > 0 && seats.All(s => s.Role != r))
            {
                AddError($"{sharePath}.role", Strings.PackEntityRoleWithoutSeat);
            }

            var fraction = Fraction($"{sharePath}.fraction", share.Fraction, required: true);
            if (role is { } known && fraction is not null)
            {
                result.Add(new EntitySharedDamageRule { Role = known, Fraction = fraction });
            }
        });
        return result;
    }

    private string? Fraction(string path, string? value, bool required)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return null;
        }

        var parts = text.Split('/', StringSplitOptions.TrimEntries);
        if (parts.Length == 2 && int.TryParse(parts[0], out var n) && int.TryParse(parts[1], out var d) && n > 0 && d > 0 && n <= d && d <= 100)
        {
            return $"{n}/{d}";
        }

        AddError(path, Strings.PackEntityFraction);
        return null;
    }

    private EntityFormsRule? EntityForms(string path, PackEntityFormsJson? forms, EntityKind? kind)
    {
        if (forms is null)
        {
            return null;
        }

        OnlyFor(path, "forms", forms, kind == EntityKind.Form);
        var creatures = new List<string>();
        ForEachText($"{path}.forms.creatureIndexes", forms.CreatureIndexes, (creaturePath, value) =>
        {
            if (Reference(creaturePath, value) is { } index && !creatures.Contains(index))
            {
                creatures.Add(index);
                _companionCreatureReferences.Add((creaturePath, index));
            }
        });
        return new EntityFormsRule { CreatureIndexes = creatures };
    }
}
