using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static partial class SheetCalculator
{
    private static string? RacialSpellcastingAbility(RaceInfo? race, SubraceInfo? subrace)
    {
        var grantsSpells = (race?.Grants.HasSpells ?? false) || (subrace?.Grants.HasSpells ?? false);
        var ability = subrace?.Grants.SpellcastingAbility ?? race?.Grants.SpellcastingAbility;
        return grantsSpells && ability is not null && Abilities.IsValid(ability) ? ability : null;
    }

    private static IEnumerable<ResourceTemplate> RacialSpellResources(RaceInfo? race, SubraceInfo? subrace, int level, SheetVariables variables)
    {
        var sources = new[] { (Grants: race?.Grants, Names: race?.SpellNames), (Grants: subrace?.Grants, Names: subrace?.SpellNames) };
        var seen = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (grants, names) in sources)
        {
            foreach (var spell in grants?.Spells ?? [])
            {
                if (spell.Uses is not { } uses || (spell.MinLevel ?? 0) > level || !seen.Add(spell.Index))
                {
                    continue;
                }

                var key = $"{CharacterSpell.OriginClassIndex}.{spell.Index}";
                var name = names?.GetValueOrDefault(spell.Index) ?? spell.Index;
                yield return new ResourceTemplate(
                    key.Length > Dnd5eCharacter.IndexMaxLength ? key[..Dnd5eCharacter.IndexMaxLength] : key,
                    name.Length > CharacterResource.NameMaxLength ? name[..CharacterResource.NameMaxLength] : name,
                    Math.Min(uses.Max, CharacterResource.MaxUses),
                    uses.Recharge)
                {
                    SourceKind = ResourceSourceKinds.Spell,
                    SourceIndex = spell.Index,
                    RechargeText = uses.RechargeText,
                    Localized = uses.Localized,
                    Regain = ResourceRegain.Evaluate(uses.Regain, variables),
                };
            }
        }
    }

    private static IEnumerable<string> RacialAtWillSpells(RaceInfo? race, SubraceInfo? subrace) =>
        new[] { race?.Grants, subrace?.Grants }.OfType<OptionGrants>().SelectMany(g => ChoiceEffects.AtWillKeys(g, CharacterSpell.OriginClassIndex));

    private static IEnumerable<ResourceTemplate> NaturalWeaponResources(IEnumerable<NaturalWeaponValue> weapons, SheetVariables variables)
    {
        var seen = new HashSet<string>(StringComparer.Ordinal);
        foreach (var natural in weapons)
        {
            if (natural.Weapon.Uses is not { } uses || !seen.Add(natural.Weapon.Name))
            {
                continue;
            }

            var key = $"{ResourceSourceKinds.NaturalWeapon}.{natural.Weapon.Name.ToLowerInvariant().Replace(' ', '-')}";
            var name = natural.Weapon.Name;
            yield return new ResourceTemplate(
                key.Length > Dnd5eCharacter.IndexMaxLength ? key[..Dnd5eCharacter.IndexMaxLength] : key,
                name.Length > CharacterResource.NameMaxLength ? name[..CharacterResource.NameMaxLength] : name,
                Math.Min(uses.Max, CharacterResource.MaxUses),
                uses.Recharge)
            {
                Source = natural.Label,
                SourceKind = ResourceSourceKinds.NaturalWeapon,
                SourceIndex = natural.Weapon.Name,
                RechargeText = uses.RechargeText,
                Localized = LocalizedText.Merge(natural.Weapon.Localized, uses.Localized),
                Regain = ResourceRegain.Evaluate(uses.Regain, variables),
            };
        }
    }

    private static (List<ResistanceValue> Resistances, (TraitOption Option, string Source)? Breath) OriginTraits(Dnd5eCharacter character, RaceInfo? race, SubraceInfo? subrace)
    {
        var resistances = new List<ResistanceValue>();
        (TraitOption, string)? breath = null;
        void Add(string damageType, string source, string label)
        {
            if (resistances.All(r => r.DamageType != damageType))
            {
                resistances.Add(new ResistanceValue(damageType, source, label));
            }
        }

        foreach (var type in race?.Resistances ?? [])
        {
            Add(type, BreakdownSources.Race, race!.Name.Length > 0 ? race.Name : BreakdownLabels.Race);
        }

        foreach (var type in subrace?.Resistances ?? [])
        {
            Add(type, BreakdownSources.Subrace, subrace!.Name.Length > 0 ? subrace.Name : BreakdownLabels.Subrace);
        }

        foreach (var choice in character.OriginChoices.Where(c => c.Selection.Kind == OriginChoiceKeys.TraitOptionKind))
        {
            var isSubrace = OriginChoiceKeys.IsSubrace(choice.Key);
            var prefix = (isSubrace ? OriginChoiceKeys.SubracePrefix : OriginChoiceKeys.RacePrefix) + OriginChoiceKeys.TraitPrefix;
            if (!choice.Key.StartsWith(prefix, StringComparison.Ordinal))
            {
                continue;
            }

            var traitKey = choice.Key[prefix.Length..];
            var trait = (isSubrace ? subrace?.Choices : race?.Choices)?.TraitOptions.FirstOrDefault(t => t.Key == traitKey);
            var source = isSubrace ? BreakdownSources.Subrace : BreakdownSources.Race;
            foreach (var item in choice.Selection.Selected)
            {
                if (trait?.Options.FirstOrDefault(o => o.Index == item.Index) is not { } option)
                {
                    continue;
                }

                if (option.DamageType is { } damageType)
                {
                    Add(damageType, source, option.Name);
                }

                if (option.BreathWeapon is not null && breath is null)
                {
                    breath = (option, source);
                }
            }
        }

        return (resistances, breath);
    }
}
