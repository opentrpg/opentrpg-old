using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Tests.Characters;

public partial class CompanionTests
{
    private static readonly CompanionBeast Wolf = new(
        "lobo-ejemplo",
        "Lobo de ejemplo",
        "Medium",
        0.25,
        13,
        11,
        new Dictionary<string, int> { ["dex"] = 4 },
        new Dictionary<string, int> { ["perception"] = 3 },
        [
            new CompanionBeastAction("Multiattack", "Two bites.", null, [], true),
            new CompanionBeastAction("Bite", "Melee Weapon Attack.", 4, [new CompanionDamage("2d4+2", "Piercing"), new CompanionDamage("1d6", "Poison")], false),
            new CompanionBeastAction("Howl", "Frightens.", null, [], false) { Save = new CompanionSave(11, "wis") },
        ])
    {
        Abilities = new Dictionary<string, int> { ["str"] = 12, ["dex"] = 15, ["con"] = 12, ["int"] = 3, ["wis"] = 12, ["cha"] = 6 },
        Speeds = new Dictionary<string, int> { ["walk"] = 40 },
        HitDie = 8,
        HitDiceCount = 2,
    };

    private static CompanionVariables Variables(string? ability = null, IReadOnlyDictionary<string, int>? bonuses = null) =>
        new(new OwnerValues(), Wolf, ability) { AbilityBonuses = bonuses ?? new Dictionary<string, int>() };

    private static CompanionStatBlock Calculate(CompanionRule rule, string? ability = null, CompanionHitDiceRoll? roll = null, IReadOnlyDictionary<string, int>? bonuses = null, int? maxOverride = null) =>
        CompanionCalculator.Calculate(rule, Variables(ability, bonuses), "ranger", roll, maxOverride);

    private static CompanionRule WithStats(CompanionStats stats, string? choice = null) => new()
    {
        Creatures = new CompanionCreatures { Filter = new CompanionCreatureFilter { MaxChallengeRating = 1 } },
        AbilityChoice = choice is null ? null : new CompanionAbilityChoice(choice, ["int", "wis"]),
        Stats = stats,
    };

    private sealed class OwnerValues : IFormulaVariables
    {
        private readonly Dictionary<string, int> _values = new()
        {
            ["prof"] = 3,
            ["level"] = 6,
            ["classLevel"] = 5,
            ["spellAttack"] = 6,
            ["spellDc"] = 14,
            ["ac"] = 16,
            ["hpMax"] = 40,
            ["mod:int"] = 3,
            ["mod:wis"] = 2,
        };

        public int Value(FormulaScope scope, string name) =>
            scope == FormulaScope.Unscoped ? _values.GetValueOrDefault(name) : _values.GetValueOrDefault(name);
    }
}
