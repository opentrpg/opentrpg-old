using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class ModifierFormula
{
    public const string CharacterLevel = "characterLevel";
    public const string HalfCharacterLevel = "halfCharacterLevel";
    public const string WalkingSpeed = "walk";

    public static IReadOnlyList<ResourceFormula.Term>? Parse(string? formula, bool allowWalk = false) =>
        ResourceFormula.Parse(formula, s => IsSymbol(s) || (allowWalk && s == WalkingSpeed));

    public static bool IsSymbol(string text) => ResourceFormula.IsSymbol(text) || text is CharacterLevel or HalfCharacterLevel;

    public sealed record Context(int ProficiencyBonus, int ClassLevel, int CharacterLevel, Func<string, int> AbilityModifier, int WalkingSpeed = 0);

    public static IReadOnlyList<BreakdownPart>? Parts(string formula, string origin, Context context)
    {
        ArgumentNullException.ThrowIfNull(context);
        if (Parse(formula, allowWalk: true) is not { } terms)
        {
            return null;
        }

        var parts = new List<BreakdownPart>();
        foreach (var term in terms)
        {
            if (term.Symbol is not { } symbol)
            {
                parts.Add(new BreakdownPart(BreakdownSources.Feature, origin, term.Factor));
                continue;
            }

            var (source, label, value) = symbol switch
            {
                CharacterLevel => (BreakdownSources.Feature, BreakdownLabels.CharacterLevel, context.CharacterLevel),
                HalfCharacterLevel => (BreakdownSources.Feature, BreakdownLabels.HalfCharacterLevel, context.CharacterLevel / 2),
                WalkingSpeed => (BreakdownSources.Feature, BreakdownLabels.WalkingSpeed, context.WalkingSpeed),
                ResourceFormula.ProficiencyBonus => (BreakdownSources.Feature, BreakdownLabels.Proficiency.ToLowerInvariant(), context.ProficiencyBonus),
                ResourceFormula.ClassLevel => (BreakdownSources.Feature, BreakdownLabels.ClassLevel.ToLowerInvariant(), context.ClassLevel),
                ResourceFormula.HalfClassLevel => (BreakdownSources.Feature, BreakdownLabels.HalfClassLevel.ToLowerInvariant(), context.ClassLevel / 2),
                _ => (BreakdownSources.Feature, BreakdownLabels.Ability(symbol[ResourceFormula.ModifierPrefix.Length..]), context.AbilityModifier(symbol[ResourceFormula.ModifierPrefix.Length..])),
            };
            var text = term.Factor == 1 ? label : $"{term.Factor} × {label}";
            parts.Add(new BreakdownPart(source, $"{origin}: {text}", term.Factor * value));
        }

        return parts;
    }
}
