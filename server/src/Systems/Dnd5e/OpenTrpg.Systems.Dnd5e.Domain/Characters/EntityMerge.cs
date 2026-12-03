using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using M = OpenTrpg.Systems.Dnd5e.Domain.Catalog.EntityMergeValues;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class EntityMerge
{
    public const string Walk = "walk";

    public static CharacterSheet Apply(CharacterSheet sheet, EntityBlock block, EntityMergeRule merge)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(block);
        ArgumentNullException.ThrowIfNull(merge);
        var state = new MergeState(sheet, block);
        var abilities = new Dictionary<string, AbilityValue>(sheet.Abilities, StringComparer.Ordinal);
        foreach (var (ability, own) in sheet.Abilities)
        {
            var mode = merge.Ability(ability);
            if (mode == M.Owner || !block.Abilities.TryGetValue(ability, out var score))
            {
                continue;
            }

            var chosen = mode == M.Best ? Math.Max(own.Score, score) : score;
            if (chosen != own.Score)
            {
                abilities[ability] = new AbilityValue(chosen, AbilityRules.Modifier(chosen), false);
                state.Deltas[ability] = AbilityRules.Modifier(chosen) - own.Modifier;
                state.Replace(OverrideFields.Ability(ability), chosen);
            }
        }

        var saves = sheet.SavingThrows.ToDictionary(
            s => s.Key,
            s => s.Value with { Value = state.Pick(OverrideFields.Save(s.Key), state.Shift(OverrideFields.Save(s.Key), s.Value.Value, s.Key), block.Save(s.Key), merge.SavingThrows) },
            StringComparer.Ordinal);
        var skills = sheet.Skills
            .Select(s => s with { Value = state.Pick(OverrideFields.Skill(s.Index), state.Shift(OverrideFields.Skill(s.Index), s.Value, s.Ability), block.Skill(s.Index, s.Ability), merge.Skills) })
            .ToList();
        int Passive(string key, int value, string skill) =>
            state.Moved(key, value, (skills.FirstOrDefault(s => s.Index == skill)?.Value ?? 0) - (sheet.Skills.FirstOrDefault(s => s.Index == skill)?.Value ?? 0));
        var armorClass = merge.ArmorClass == M.Owner || block.ArmorClass is not { } entityAc
            ? sheet.ArmorClass
            : state.Pick(OverrideFields.ArmorClass, sheet.ArmorClass, entityAc, merge.ArmorClass, block.ArmorClassParts);
        var (speed, speeds) = Speeds(sheet, block, merge.Speed, state);
        var sized = merge.Size == M.Entity && block.Size is { Length: > 0 };
        return Defenses(sheet, block, merge.Resistances) with
        {
            Abilities = abilities,
            SavingThrows = saves,
            Skills = skills,
            PassivePerception = Passive(OverrideFields.PassivePerception, sheet.PassivePerception, "perception"),
            PassiveInvestigation = Passive(SheetCalculator.PassiveInvestigationKey, sheet.PassiveInvestigation, "investigation"),
            PassiveInsight = Passive(SheetCalculator.PassiveInsightKey, sheet.PassiveInsight, "insight"),
            Initiative = state.Shift(OverrideFields.Initiative, sheet.Initiative, Abilities.Dex),
            ArmorClass = armorClass,
            Speed = speed,
            Speeds = speeds,
            Size = sized ? block.Size! : sheet.Size,
            SizeSource = sized ? block.Name : sheet.SizeSource,
            Breakdowns = state.Breakdowns,
        };
    }

    private static (int Speed, IReadOnlyList<SpeedValue> Speeds) Speeds(CharacterSheet sheet, EntityBlock block, string? mode, MergeState state)
    {
        if (mode == M.Owner || block.Speeds.Count == 0)
        {
            return (sheet.Speed, sheet.Speeds);
        }

        var best = mode == M.Best;
        var walk = block.Speeds.GetValueOrDefault(Walk);
        var speed = state.Pick(OverrideFields.Speed, sheet.Speed, walk, mode);
        var modes = block.Speeds.Keys.Where(m => m != Walk)
            .Concat(best ? sheet.Speeds.Select(s => s.Mode) : [])
            .Distinct(StringComparer.Ordinal)
            .Select(m =>
            {
                var own = sheet.Speeds.FirstOrDefault(s => s.Mode == m);
                int? entity = block.Speeds.TryGetValue(m, out var feet) ? feet : null;
                return own is null || entity is { } value && (!best || value > own.Feet)
                    ? new SpeedValue(m, state.Replace(SheetCalculator.SpeedKey(m), entity ?? 0))
                    : own;
            })
            .ToList();
        return (speed, modes);
    }

    private static CharacterSheet Defenses(CharacterSheet sheet, EntityBlock block, string? mode)
    {
        if (mode == M.Owner)
        {
            return sheet;
        }

        var keep = mode == M.Both;
        return sheet with
        {
            Resistances = [.. keep ? sheet.Resistances : [], .. block.DamageResistances.Select(t => new ResistanceValue(t, BreakdownSources.Entity, block.Label))],
            Immunities = [.. keep ? sheet.Immunities : [], .. block.DamageImmunities.Select(t => new SourcedValue(t, BreakdownSources.Entity, block.Label))],
            ConditionImmunities = [.. keep ? sheet.ConditionImmunities : [], .. block.ConditionImmunities.Select(t => new SourcedValue(t, BreakdownSources.Entity, block.Label))],
        };
    }

    private sealed class MergeState(CharacterSheet sheet, EntityBlock block)
    {
        public Dictionary<string, int> Deltas { get; } = new(StringComparer.Ordinal);

        public Dictionary<string, ValueBreakdown> Breakdowns { get; } = new(sheet.Breakdowns, StringComparer.Ordinal);

        public int Replace(string key, int value, IReadOnlyList<BreakdownPart>? extra = null)
        {
            var parts = extra ?? [];
            Breakdowns[key] = new ValueBreakdown(value, [new BreakdownPart(BreakdownSources.Entity, block.Label, value - parts.Sum(p => p.Value)), .. parts]);
            return value;
        }

        public int Shift(string key, int value, string ability) => Moved(key, value, Deltas.GetValueOrDefault(ability));

        public int Moved(string key, int value, int delta)
        {
            if (delta == 0)
            {
                return value;
            }

            var parts = Breakdowns.TryGetValue(key, out var current) ? current.Parts : [];
            Breakdowns[key] = new ValueBreakdown(value + delta, [.. parts, new BreakdownPart(BreakdownSources.Entity, block.Label, delta)]);
            return value + delta;
        }

        public int Pick(string key, int own, int? entity, string? mode, IReadOnlyList<BreakdownPart>? extra = null)
        {
            if (entity is not { } value || mode == M.Owner || (mode == M.Best && own >= value))
            {
                return own;
            }

            return Replace(key, value, extra);
        }
    }
}
