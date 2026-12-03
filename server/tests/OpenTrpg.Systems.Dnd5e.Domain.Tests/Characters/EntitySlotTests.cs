using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public class EntitySlotTests
{
    private static readonly DateTimeOffset Now = new(2026, 12, 3, 12, 0, 0, TimeSpan.Zero);

    private static readonly EntityRule Armed = EntityTests.Vehicle with
    {
        Slots =
        [
            new EntitySlotRule
            {
                Key = "brazo", Count = 2, WieldAs = EntitySlotValues.TwoHanded, Proficient = true,
                Allowed = new EntitySlotAllowedRule { Categories = [EntitySlotValues.Martial] },
                Reload = [new EntityReloadRule { ActionKind = SeatCosts.Action }, new EntityReloadRule { ActionKind = SeatCosts.Action, Count = 2, WhenProperty = "pesada-ejemplo" }],
            },
        ],
        SlotLimits = [new EntitySlotLimitRule { Range = EntitySlotValues.Ranged, Max = 1 }],
    };

    private static InstallCandidate Weapon(string name, string category = EntitySlotValues.Martial, bool ranged = false) =>
        new(Guid.NewGuid(), name, EntitySlotValues.Weapon, category, ranged);

    private static AppliedEntityUpgrade Upgrade(string index, int level, EntityUpgradeRule rule) => new(index, index, level, rule);

    [Fact]
    public void Installing_checks_category_slot_count_range_limit_and_the_change_window()
    {
        var entity = CharacterEntity.CreateVehicle(Guid.NewGuid(), Guid.NewGuid(), Armed, "taller", null, 30, Now);
        Assert.True(entity.SlotWindowOpen);
        var ranged = new HashSet<Guid>();
        var bow = Weapon("Arco de ejemplo", ranged: true);
        ranged.Add(bow.ItemId);

        entity.Install(Armed, "brazo", bow, ranged.Contains, dm: false, Now);
        var crossbow = Weapon("Ballesta de ejemplo", ranged: true);
        Assert.Throws<DomainException>(() => entity.Install(Armed, "brazo", crossbow, ranged.Contains, dm: false, Now));
        Assert.Throws<DomainException>(() => entity.Install(Armed, "brazo", Weapon("Daga de ejemplo", EntitySlotValues.Simple), ranged.Contains, dm: false, Now));
        Assert.Throws<DomainException>(() => entity.Install(Armed, "brazo", new InstallCandidate(Guid.NewGuid(), "Cuerda", null, null, false), ranged.Contains, dm: false, Now));
        entity.Install(Armed, "brazo", Weapon("Maza de ejemplo"), ranged.Contains, dm: false, Now);
        Assert.Throws<DomainException>(() => entity.Install(Armed, "brazo", Weapon("Hacha de ejemplo"), ranged.Contains, dm: false, Now));
        Assert.Equal(2, entity.Installed.Count);

        entity.TakeDamage(3, Now);
        Assert.False(entity.SlotWindowOpen);
        Assert.Throws<DomainException>(() => entity.Uninstall(Armed, "brazo", bow.ItemId, dm: false, Now));
        entity.Uninstall(Armed, "brazo", bow.ItemId, dm: true, Now);
        Assert.Single(entity.Installed);
        Assert.True(EntitySlotValues.WindowOpensOn(EntitySlotValues.LongRest, longRest: true));
        Assert.False(EntitySlotValues.WindowOpensOn(EntitySlotValues.LongRest, longRest: false));
        Assert.True(EntitySlotValues.WindowOpensOn(EntitySlotValues.ShortOrLongRest, longRest: false));
        Assert.Single(entity.ClearInstalled(Now));
        Assert.Empty(entity.Installed);
    }

    [Fact]
    public void Upgrades_apply_in_level_order_and_toggles_override_size_while_on()
    {
        var cabin = Upgrade("cabina-ejemplo", 3, new EntityUpgradeRule
        {
            Entity = Armed.Key,
            StatBlock = new EntityStatBlockPatch { Speed = new Dictionary<string, int> { ["climb"] = 20 }, Senses = new Dictionary<string, int> { ["darkvision"] = 60 } },
            Modifiers =
            [
                new ChoiceModifier(ItemModifierKind.ArmorClassBonus, null, 1, null),
                new ChoiceModifier(ItemModifierKind.SaveBonus, "con", 2, null),
            ],
            Seats = [new EntitySeatRule { Key = "litera", Role = SeatRole.Passenger }],
        });
        var legs = Upgrade("patas-ejemplo", 7, new EntityUpgradeRule
        {
            Entity = Armed.Key,
            Toggles = [new EntityToggleRule { Key = "plegado", Name = "Plegado", Size = "Medium", BlocksEntering = true }],
        });
        var pneumatic = Upgrade("neumatica-ejemplo", 18, new EntityUpgradeRule
        {
            Entity = Armed.Key,
            InstalledEnhancement = new EntityEnhancementRule { Modifiers = [new ItemModifier(ItemModifierKind.DamageBonus, null, 2)], Properties = ["empuje-ejemplo"] },
        });

        var open = EntityUpgrades.Apply(Armed, [cabin, legs, pneumatic], []);
        Assert.Equal("Large", open.StatBlock.Size);
        Assert.Equal(20, open.StatBlock.Speed["climb"]);
        Assert.Equal(60, open.StatBlock.Senses["darkvision"]);
        Assert.Contains(open.Seats, s => s.Key == "litera");
        Assert.Equal(1, Assert.Single(open.ArmorClassParts).Value);
        Assert.Equal(ItemModifierKind.SaveBonus, Assert.Single(open.UpgradeModifiers).Modifier.Kind);
        Assert.False(open.BlocksEntering);
        Assert.Single(EntityInside.For(open, open.Seats[0]).Upgrades);
        Assert.Empty(EntityInside.For(open, open.Seats[1]).Upgrades);

        var folded = EntityUpgrades.Apply(Armed, [cabin, legs, pneumatic], ["plegado"]);
        Assert.Equal("Medium", folded.StatBlock.Size);
        Assert.True(folded.BlocksEntering);

        var entity = CharacterEntity.CreateVehicle(Guid.NewGuid(), Guid.NewGuid(), folded, "taller", null, 30, Now);
        Assert.Throws<DomainException>(() => entity.SetToggle(folded, "plegado", true, occupants: 1, Now));
        entity.SetToggle(folded, "plegado", true, occupants: 0, Now);
        Assert.Equal(["plegado"], entity.TogglesOn);

        var maul = Weapon("Maza de ejemplo");
        entity.Install(folded, "brazo", maul, _ => false, dm: false, Now);
        Assert.Throws<DomainException>(() => entity.Enhance(folded, "brazo", maul.ItemId, "cabina-ejemplo", dm: false, Now));
        entity.Enhance(folded, "brazo", maul.ItemId, "neumatica-ejemplo", dm: false, Now);
        Assert.Equal("neumatica-ejemplo", Assert.Single(entity.Installed).EnhancementIndex);
        Assert.Equal(2, pneumatic.Rule.InstalledEnhancement!.Sum(ItemModifierKind.DamageBonus));
    }

    [Fact]
    public void An_upgrade_survives_its_json()
    {
        var rule = new EntityUpgradeRule
        {
            Entity = "coloso-ejemplo",
            Toggles = [new EntityToggleRule { Key = "plegado", Name = "Plegado", Size = "Medium", BlocksEntering = true }],
            InstalledEnhancement = new EntityEnhancementRule { Modifiers = [new ItemModifier(ItemModifierKind.AttackBonus, null, 1)], Text = "Texto de ejemplo." },
        };

        var parsed = EntityUpgradeRule.Parse(EntityRuleJson.ToJson(rule))!;

        Assert.True(parsed.Toggles[0].BlocksEntering);
        Assert.Equal(1, parsed.InstalledEnhancement!.Sum(ItemModifierKind.AttackBonus));
        Assert.Null(EntityUpgradeRule.Parse("{}"));
    }

    [Fact]
    public void A_slot_is_labelled_by_its_name_or_its_key_and_the_refusal_uses_the_label()
    {
        Assert.Equal("brazo", Armed.Slots[0].Label);
        var named = Armed with { Slots = [Armed.Slots[0] with { Name = "Brazo de ejemplo" }] };
        Assert.Equal("Brazo de ejemplo", EntityRuleJson.Parse(EntityRuleJson.ToJson(named))!.Slots[0].Label);

        var entity = CharacterEntity.CreateVehicle(Guid.NewGuid(), Guid.NewGuid(), named, "taller", null, 30, Now);
        var refused = Assert.Throws<DomainException>(() => entity.Install(named, "brazo", Weapon("Daga de ejemplo", EntitySlotValues.Simple), _ => false, dm: false, Now));
        Assert.Contains("Brazo de ejemplo", refused.Message, StringComparison.Ordinal);
    }
}
