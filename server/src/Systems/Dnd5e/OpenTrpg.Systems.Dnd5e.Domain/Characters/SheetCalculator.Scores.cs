using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private static BreakdownBuilder AbilityScore(
        Dnd5eCharacter character,
        string ability,
        RaceInfo? race,
        SubraceInfo? subrace,
        ChoiceEffects choices,
        List<ActiveModifier> modifiers,
        HashSet<ActiveModifier> appliedSets)
    {
        var builder = new BreakdownBuilder().Add(BreakdownSources.Base, BreakdownLabels.BaseScore, character.BaseAbilities[ability]);
        if (character.ApplyRacialBonuses)
        {
            var raceBonus = (race?.AbilityBonuses ?? []).Where(b => b.Ability == ability).Sum(b => b.Bonus);
            if (raceBonus != 0)
            {
                builder.Add(BreakdownSources.Race, BreakdownLabels.Race, raceBonus);
            }

            var subraceBonus = (subrace?.AbilityBonuses ?? []).Where(b => b.Ability == ability).Sum(b => b.Bonus);
            if (subraceBonus != 0)
            {
                builder.Add(BreakdownSources.Subrace, BreakdownLabels.Subrace, subraceBonus);
            }

            foreach (var bonus in choices.OriginAbilityBonuses.Where(b => b.Ability == ability))
            {
                builder.Add(bonus.Source, bonus.Label, bonus.Amount);
            }
        }

        var natural = builder.Total;
        foreach (var increase in choices.AbilityIncreases.Where(i => i.Ability == ability))
        {
            builder.Add(increase.Source, increase.Label, increase.Amount, increase.Key);
        }

        foreach (var m in choices.Modifiers.Where(m => m.Kind == ItemModifierKind.AbilityBonus && m.Target == ability && m.Condition is null && m.Formula is null))
        {
            builder.Add(BreakdownSources.Feature, m.Label, m.Value, m.PartKey);
        }

        var (cap, capLabel) = AbilityCap(ability, choices);
        if (capLabel is not null)
        {
            if (builder.Total > cap)
            {
                builder.SetTo(BreakdownSources.Feature, BreakdownLabels.AbilityMax(cap, capLabel), cap);
            }
        }
        else if (builder.Total > ImprovementMaxScore && builder.Total > natural)
        {
            builder.SetTo(BreakdownSources.Feature, BreakdownLabels.ImprovementLimit, Math.Max(ImprovementMaxScore, natural));
        }

        foreach (var m in modifiers.Where(m => m.Modifier.Kind == ItemModifierKind.AbilityBonus && m.Modifier.Target == ability))
        {
            builder.Add(BreakdownSources.Item, m.ItemName, m.Modifier.Value);
        }

        var set = modifiers
            .Where(m => m.Modifier.Kind == ItemModifierKind.AbilitySet && m.Modifier.Target == ability)
            .OrderByDescending(m => m.Modifier.Value)
            .FirstOrDefault();
        if (set is not null && set.Modifier.Value > builder.Total)
        {
            builder.SetTo(BreakdownSources.Item, set.ItemName, set.Modifier.Value);
            appliedSets.Add(set);
        }

        return builder;
    }

    private static BreakdownBuilder ArmorClass(EquippedGear gear, Func<string, int> mod, IEnumerable<FeatureModifier> formulas)
    {
        var standard = StandardArmorClass(gear, mod);

        foreach (var formula in formulas)
        {
            var candidate = new BreakdownBuilder().Add(BreakdownSources.Feature, formula.Label, formula.Value);
            foreach (var ability in formula.Abilities)
            {
                candidate.Add(BreakdownSources.Ability, BreakdownLabels.Ability(ability), mod(ability));
            }

            if (gear.HasShield && formula.AllowShield)
            {
                candidate.Add(BreakdownSources.Shield, gear.ShieldName ?? BreakdownLabels.Shield, gear.ShieldArmorClass);
            }

            if (candidate.Total > standard.Total)
            {
                standard = candidate;
            }
        }

        return standard;
    }

    private static BreakdownBuilder StandardArmorClass(EquippedGear gear, Func<string, int> mod)
    {
        var dex = mod(Abilities.Dex);
        var shield = gear.HasShield ? gear.ShieldArmorClass : 0;
        var builder = new BreakdownBuilder();

        if (gear.ArmorClassBase is { } armorBase)
        {
            builder.Add(BreakdownSources.Armor, gear.ArmorName ?? BreakdownLabels.Armor, armorBase);
            if (gear.AddDexModifier)
            {
                builder.Add(BreakdownSources.Ability, BreakdownLabels.Ability(Abilities.Dex), gear.MaxDexBonus is { } maxDex ? Math.Min(dex, maxDex) : dex);
            }
        }
        else
        {
            builder.Add(BreakdownSources.Base, BreakdownLabels.Unarmored, 10).Add(BreakdownSources.Ability, BreakdownLabels.Ability(Abilities.Dex), dex);
        }

        if (gear.HasShield)
        {
            builder.Add(BreakdownSources.Shield, gear.ShieldName ?? BreakdownLabels.Shield, shield);
        }

        return builder;
    }
}
