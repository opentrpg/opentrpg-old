using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class EntityTests
{
    internal static readonly EntityRule Vehicle = new()
    {
        Key = "coloso-ejemplo",
        Kind = EntityKind.Vehicle,
        Name = "Coloso de ejemplo",
        Types = ["construct"],
        StatBlock = new EntityStatBlockRule { Size = "Large", ArmorClass = "13+owner:mod:int", HitPoints = "10*owner:classLevel", Speed = new Dictionary<string, int> { ["walk"] = 35 } },
        Seats =
        [
            new EntitySeatRule { Key = "mando", Role = SeatRole.Pilot, Sizes = ["Small", "Medium"], Enter = new EntitySeatMove { Cost = SeatCosts.HalfMovement }, Cover = "total" },
            new EntitySeatRule { Key = "banco", Role = SeatRole.Passenger, Count = 2, FromLevel = 10 },
        ],
        SharedDamage = [new EntitySharedDamageRule { Role = SeatRole.Pilot, Fraction = "1/2" }],
        Repairs = new EntityRepairsRule
        {
            Quick = new EntityQuickRepairRule { Time = "1 minute", SpeedFraction = "1/2" },
            ShortRest = new EntityHitDiceRepairRule { PerDie = "die+owner:mod:int" },
        },
        Replacement = new EntityReplacementRule { Cost = new EntityCost { Amount = 400, Currency = "gp" } },
    };

    internal static readonly EntityRule Form = new() { Key = "forma-ejemplo", Kind = EntityKind.Form, Name = "Forma de ejemplo" };

    [Fact]
    public void The_rule_survives_its_json_and_forms_get_an_implicit_self_seat()
    {
        var parsed = EntityRuleJson.Parse(EntityRuleJson.ToJson(Vehicle))!;

        Assert.Equal(["mando", "banco"], parsed.Seats.Select(s => s.Key));
        Assert.True(parsed.Seats[0].CoverFromOutside);
        Assert.Equal(17, parsed.SharedDamage[0].ShareOf(35));
        Assert.Equal("gp", parsed.Replacement!.Cost.Currency);
        Assert.Equal(EntityRule.SelfSeat, Assert.Single(Form.SeatsOrSelf).Key);
        Assert.Null(EntityRuleJson.Parse("{\"key\":\"x\",\"kind\":\"vehicle\",\"name\":\"X\"}"));
    }

    [Fact]
    public void Entity_formulas_read_owner_and_self_names_and_reject_unscoped_character_names()
    {
        var variables = new EntityVariables(3, 7, 9, new Dictionary<string, int> { ["int"] = 4 }, new Dictionary<string, int> { ["int"] = 18 })
        {
            Speeds = Vehicle.StatBlock.Speed,
        };

        Assert.Equal(70, EntityFormulas.Evaluate(Vehicle.StatBlock.HitPoints, EntityFormulas.Vocabulary, variables));
        Assert.Equal(17, EntityFormulas.Evaluate(Vehicle.StatBlock.ArmorClass, EntityFormulas.Vocabulary, variables));
        Assert.Equal(38, EntityFormulas.Evaluate("self:speed:walk+pilot:prof", EntityFormulas.Vocabulary, variables));
        Assert.Null(EntityFormulas.Evaluate("10*classLevel", EntityFormulas.Vocabulary, variables));
        Assert.Null(EntityFormulas.Evaluate("die", EntityFormulas.Vocabulary, variables));
    }

    [Fact]
    public void Seats_check_size_level_and_free_places()
    {
        var bench = Vehicle.Seat("banco")!;
        var entity = NewVehicle(30);
        var first = CharacterEntityOccupant.Seat(entity.Id, Guid.NewGuid(), bench, 0, Now);

        Assert.False(Vehicle.Seat("mando")!.AllowsSize("Large"));
        Assert.False(bench.AvailableAt(9));
        Assert.True(bench.AvailableAt(10));
        Assert.Equal(1, CharacterEntityOccupant.FreeIndex(bench, [first]));
        Assert.Equal(-1, CharacterEntityOccupant.FreeIndex(bench, [first, CharacterEntityOccupant.Seat(entity.Id, Guid.NewGuid(), bench, 1, Now)]));
    }

    [Fact]
    public void Shared_damage_halves_the_incoming_amount_to_the_pilot_through_its_own_damage()
    {
        var entity = NewVehicle(30);
        entity.SetHitPoints(null, 6, 30, Now);
        var pilot = Pilot(out var sheet);
        pilot.ApplyCombatUpdate(new CombatUpdate { TemporaryHitPoints = 4, ConcentratingOnSpellIndex = "bless" }, sheet.HitPointsMax, Now);
        var passenger = Pilot(out _);
        var seats = new List<(CharacterEntityOccupant, Dnd5eCharacter)>
        {
            (CharacterEntityOccupant.Seat(entity.Id, pilot.Id, Vehicle.Seat("mando")!, 0, Now), pilot),
            (CharacterEntityOccupant.Seat(entity.Id, passenger.Id, Vehicle.Seat("banco")!, 0, Now), passenger),
        };

        var result = SharedDamage.Apply(entity, Vehicle, 25, seats, Now);

        Assert.Equal((6, 11), (result.Absorbed, entity.HitPointsCurrent));
        var share = Assert.Single(result.Shares);
        Assert.Equal((pilot.Id, 12), (share.CharacterId, share.Amount));
        Assert.Equal((4, sheet.HitPointsMax - 8), (share.Result.AbsorbedByTemporary, pilot.HitPointsCurrent));
        Assert.Equal(10, share.Result.ConcentrationCheckDc);
    }

    [Fact]
    public void A_vehicle_at_zero_stays_occupied_inactive_and_still_hurts_its_pilot()
    {
        var entity = NewVehicle(10);
        var pilot = Pilot(out var sheet);
        var seats = new List<(CharacterEntityOccupant, Dnd5eCharacter)> { (CharacterEntityOccupant.Seat(entity.Id, pilot.Id, Vehicle.Seat("mando")!, 0, Now), pilot) };

        SharedDamage.Apply(entity, Vehicle, 30, seats, Now);
        var again = SharedDamage.Apply(entity, Vehicle, 4, seats, Now);

        Assert.Equal((0, EntityStatus.Inactive), (entity.HitPointsCurrent, entity.Status));
        Assert.Equal(sheet.HitPointsMax - 17, pilot.HitPointsCurrent);
        Assert.Equal(2, Assert.Single(again.Shares).Amount);
        Assert.Equal(new Dictionary<string, int> { ["walk"] = 0 }, entity.Speeds(Vehicle));
    }

    [Fact]
    public void Quick_repair_halves_speed_until_the_next_damage_and_needs_zero_hit_points()
    {
        var entity = NewVehicle(10);
        Assert.Equal(DomainErrorKind.Conflict, Assert.Throws<DomainException>(() => entity.StartQuickRepair(Vehicle, Now)).Kind);
        entity.TakeDamage(10, Now);

        entity.StartQuickRepair(Vehicle, Now);
        Assert.Equal(15, entity.Speeds(Vehicle)["walk"]);

        entity.TakeDamage(1, Now);
        Assert.False(entity.QuickRepair);
        Assert.Equal(0, entity.Speeds(Vehicle)["walk"]);
    }

    [Fact]
    public void Hit_dice_repair_spends_the_owner_dice_and_restores_the_vehicle()
    {
        var owner = Pilot(out _);
        var entity = NewVehicle(30);
        entity.TakeDamage(30, Now);
        var variables = new EntityVariables(2, 3, 3, new Dictionary<string, int> { ["int"] = 2 }, new Dictionary<string, int> { ["int"] = 14 });

        var healing = owner.SpendHitDiceOnEntity(
            new Dictionary<string, int> { ["fighter"] = 2 }, new Dictionary<string, int> { ["fighter"] = 10 }, new FixedDice(4),
            roll => EntityFormulas.Evaluate(Vehicle.Repairs.ShortRest!.PerDie, EntityFormulas.RepairVocabulary, variables with { Die = roll }) ?? 0, Now);
        entity.Restore(healing, 30, Now);

        Assert.Equal(12, healing);
        Assert.Equal((12, EntityStatus.Active), (entity.HitPointsCurrent, entity.Status));
        Assert.Equal(1, owner.HitDiceRemaining("fighter"));
        Assert.Throws<DomainException>(() => owner.SpendHitDiceOnEntity(
            new Dictionary<string, int> { ["fighter"] = 2 }, new Dictionary<string, int> { ["fighter"] = 10 }, new FixedDice(4), r => r, Now));
    }

    [Fact]
    public void Long_rest_restore_lost_and_replacement()
    {
        var entity = NewVehicle(30);
        entity.TakeDamage(30, Now);
        entity.StartQuickRepair(Vehicle, Now);

        entity.RestoreFull(30, Now);
        Assert.Equal((30, EntityStatus.Active, false), (entity.HitPointsCurrent, entity.Status, entity.QuickRepair));

        entity.MarkLost(Now);
        Assert.Throws<DomainException>(() => entity.Restore(5, 30, Now));
        entity.Replace(30, Now);
        Assert.Equal((30, EntityStatus.Active), (entity.HitPointsCurrent, entity.Status));
    }

    [Fact]
    public void Healing_is_refused_for_excluded_creature_types_unless_the_effect_affects_them()
    {
        Assert.Equal(["construct"], EntityRule.ExcludedFromHealing(Vehicle.Types, null));
        Assert.Empty(EntityRule.ExcludedFromHealing(Vehicle.Types, ["construct"]));
        Assert.Empty(EntityRule.ExcludedFromHealing(["beast"], null));
    }

    internal static CharacterEntity NewVehicle(int maxHp) =>
        CharacterEntity.CreateVehicle(Guid.NewGuid(), Guid.NewGuid(), Vehicle, "rasgo-ejemplo", null, maxHp, Now);

    internal static Dnd5eCharacter Pilot(out CharacterSheet sheet)
    {
        var character = NewCharacter(Scores(con: 14), [new ClassEntry("fighter", null, 3)]);
        sheet = Sheet(character);
        character.Activate(sheet.HitPointsMax, Now);
        return character;
    }
}
