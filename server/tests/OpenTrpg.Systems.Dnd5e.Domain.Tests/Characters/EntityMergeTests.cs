using System.Text.Json;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using static OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters.TestCatalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class EntityMergeTests
{
    private static readonly EntityBlock Block = new("Coloso de ejemplo")
    {
        ArmorClass = 16,
        Size = "Large",
        Speeds = new Dictionary<string, int> { ["walk"] = 35, ["climb"] = 15 },
        Abilities = new Dictionary<string, int> { ["str"] = 17, ["dex"] = 17, ["con"] = 18 },
        DamageImmunities = ["poison"],
    };

    private static Dnd5eCharacter Pilot() =>
        NewCharacter(Scores(str: 10, dex: 14, con: 12, @int: 16), [new ClassEntry("fighter", null, 3)], [new ProficiencyEntry(ProficiencyType.Skill, "athletics")]);

    [Fact]
    public void A_pilot_takes_the_vehicle_defenses_and_every_changed_point_names_the_vehicle()
    {
        var own = Sheet(Pilot());
        var merge = EntityInside.For(EntityTests.Vehicle, EntityTests.Vehicle.Seats[0]).Merge with
        {
            Abilities = new Dictionary<string, string> { ["str"] = EntityMergeValues.Entity },
        };

        var merged = EntityMerge.Apply(own, Block, merge);

        Assert.Equal((16, "Large", "Coloso de ejemplo", 35), (merged.ArmorClass, merged.Size, merged.SizeSource, merged.Speed));
        Assert.Equal("Coloso de ejemplo (inside)", Assert.Single(merged.Breakdowns["armorClass"].Parts).Label);
        Assert.Equal(15, Assert.Single(merged.Speeds).Feet);
        Assert.Equal((17, 3), (merged.Abilities["str"].Score, merged.Abilities["str"].Modifier));
        Assert.Equal(own.SavingThrows["str"].Value + 3, merged.SavingThrows["str"].Value);
        Assert.Equal(("entity", 3), (merged.Breakdowns["save.str"].Parts[^1].Source, merged.Breakdowns["save.str"].Parts[^1].Value));
        Assert.Equal(own.Skills.Single(s => s.Index == "athletics").Value + 3, merged.Skills.Single(s => s.Index == "athletics").Value);
        Assert.Equal(own.Abilities["dex"], merged.Abilities["dex"]);
        Assert.Equal(own.Initiative, merged.Initiative);
        Assert.Contains(merged.Immunities, i => i.Value == "poison" && i.Source == "entity");
    }

    [Fact]
    public void Best_keeps_the_higher_value_and_a_passenger_keeps_its_own_sheet()
    {
        var own = Sheet(Pilot());
        var best = new EntityMergeRule { ArmorClass = EntityMergeValues.Best, SavingThrows = EntityMergeValues.Best }
            .Over(EntityMergeRule.Defaults(EntityKind.Vehicle, SeatRole.Passenger));

        var merged = EntityMerge.Apply(own, Block with { ArmorClass = 5 }, best);
        var passenger = EntityMerge.Apply(own, Block, EntityMergeRule.Defaults(EntityKind.Vehicle, SeatRole.Passenger));

        Assert.Equal(own.ArmorClass, merged.ArmorClass);
        Assert.Equal(Math.Max(own.SavingThrows["con"].Value, 4), merged.SavingThrows["con"].Value);
        Assert.Equal((own.ArmorClass, own.Speed, own.Size), (passenger.ArmorClass, passenger.Speed, passenger.Size));
        Assert.Empty(passenger.Immunities);
    }

    [Fact]
    public void Suspended_kinds_and_inside_modifiers_change_the_input_with_inside_labels()
    {
        var character = Pilot();
        var input = new SheetInput(character, Classes, null, null, Skills, EquippedGear.None, ChoiceEffects.None with
        {
            Modifiers = [new FeatureModifier("Defensa", ItemModifierKind.ArmorClassBonus, null, 1, null) { SourceIndex = "defensa-ejemplo" }],
        });
        var inside = new EntityInside(
            EntityMergeRule.Defaults(EntityKind.Vehicle, SeatRole.Pilot),
            new EntitySuspendRule { Features = ["defensa-ejemplo"] },
            [new ChoiceModifier(ItemModifierKind.InitiativeBonus, null, 2, null)]);

        var sheet = SheetCalculator.Calculate(EntityMerge.Suspend(input, inside, "Coloso de ejemplo"));

        Assert.Equal(SheetCalculator.Calculate(input).ArmorClass - 1, sheet.ArmorClass);
        Assert.Equal(SheetCalculator.Calculate(input).Initiative + 2, sheet.Initiative);
        Assert.Contains(sheet.Breakdowns["initiative"].Parts, p => p.Label == "Coloso de ejemplo (inside)");
    }

    [Fact]
    public void Seat_role_and_entity_atoms_read_the_occupant_row()
    {
        var condition = ConditionParser.FromJson("""{"all":[{"seatRole":"Pilot"},{"entityKind":"Vehicle"},{"entity":"coloso-ejemplo"}]}""")!;
        var piloting = new ConditionContext { Sheet = new ConditionSheetFacts { Occupancy = new EntityOccupancyFacts("coloso-ejemplo", EntityKind.Vehicle, SeatRole.Pilot) } };
        var riding = new ConditionContext { Sheet = new ConditionSheetFacts { Occupancy = new EntityOccupancyFacts("coloso-ejemplo", EntityKind.Vehicle, SeatRole.Passenger) } };

        Assert.True(ConditionEvaluator.Holds(condition, piloting));
        Assert.False(ConditionEvaluator.Holds(condition, riding));
        Assert.False(ConditionEvaluator.Holds(condition, ConditionContext.Empty));
        Assert.True(ConditionEvaluator.Holds(ConditionParser.FromJson("""{"entity":"Any"}"""), riding));
        Assert.Equal("while piloting", ConditionText.Describe(ConditionParser.FromJson("""{"seatRole":"Pilot"}""")));
        using var bad = JsonDocument.Parse("""{"seatRole":"Driver"}""");
        ConditionParser.Parse(bad.RootElement, out var issues);
        Assert.NotEmpty(issues);
    }

    [Fact]
    public void Pilot_names_read_the_seated_pilot_and_fall_back_to_the_owner()
    {
        var owner = new EntityVariables(2, 3, 3, new Dictionary<string, int> { ["str"] = 0 }, new Dictionary<string, int>());
        var pilot = new EntityVariables(4, 9, 9, new Dictionary<string, int> { ["str"] = 3 }, new Dictionary<string, int>()) { AttacksPerAction = 2 };

        Assert.Equal(2, EntityFormulas.Evaluate("pilot:prof+pilot:mod:str", EntityFormulas.Vocabulary, owner));
        Assert.Equal(7, EntityFormulas.Evaluate("pilot:prof+pilot:mod:str", EntityFormulas.Vocabulary, owner with { Pilot = pilot }));
        Assert.Equal(2, EntityFormulas.Evaluate("pilot:attacksPerAction", EntityFormulas.Vocabulary, owner with { Pilot = pilot }));
        Assert.Equal(1, EntityFormulas.Evaluate("pilot:attacksPerAction", EntityFormulas.Vocabulary, owner));
    }

    [Fact]
    public void Orders_and_the_attack_ability_follow_the_rule()
    {
        var rule = EntityTests.Vehicle with
        {
            WithoutPilot = new EntityWithoutPilotRule { Orders = ["wait", "follow"], FollowMaxDistance = 30 },
            Control = new EntityControlRule { AttackAbility = new EntityAttackAbilityRule { Choose = ["str", "dex", "int"] } },
        };
        var entity = CharacterEntity.CreateVehicle(Guid.NewGuid(), Guid.NewGuid(), rule, "taller", null, 30, Now);
        var seat = CharacterEntityOccupant.Seat(entity.Id, Guid.NewGuid(), rule.Seats[0], 0, Now);

        entity.SetOrder(rule, "follow", null, Now);
        Assert.Equal(("follow", (int?)30), (entity.Order, entity.OrderDistance));
        Assert.Throws<OpenTrpg.Core.Domain.Common.DomainException>(() => entity.SetOrder(rule, "follow", 40, Now));
        Assert.Throws<OpenTrpg.Core.Domain.Common.DomainException>(() => entity.SetOrder(rule, "guard", null, Now));

        var modifiers = new Dictionary<string, int> { ["str"] = 1, ["dex"] = 3, ["int"] = 3 };
        Assert.Equal("dex", seat.AttackAbilityFor(rule, modifiers));
        seat.ChooseAttackAbility(rule, "int");
        Assert.Equal("int", seat.AttackAbilityFor(rule, modifiers));
        Assert.Throws<OpenTrpg.Core.Domain.Common.DomainException>(() => seat.ChooseAttackAbility(rule, "cha"));
    }
}
