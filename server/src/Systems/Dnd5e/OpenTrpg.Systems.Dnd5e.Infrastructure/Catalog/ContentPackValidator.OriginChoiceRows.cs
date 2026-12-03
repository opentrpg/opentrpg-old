using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string? OriginChoices(string path, PackOriginChoicesJson? choices)
    {
        if (choices is null)
        {
            return null;
        }

        AbilityBonusChoice? abilities = null;
        if (choices.AbilityBonuses is { } bonuses)
        {
            var choose = RequiredInt($"{path}.abilityBonuses.choose", bonuses.Choose, 1, 6) ?? 1;
            var amount = bonuses.Amount is null ? 1 : RequiredInt($"{path}.abilityBonuses.amount", bonuses.Amount, 1, 2) ?? 1;
            var from = new List<OriginOption>();
            ForEachOption($"{path}.abilityBonuses.from", bonuses.From, (itemPath, value, label) =>
            {
                var ability = value.ToLowerInvariant();
                if (Abilities.IsValid(ability))
                {
                    from.Add(new OriginOption(ability, label ?? BreakdownLabels.Ability(ability)));
                }
                else
                {
                    AddError(itemPath, Strings.PackAbilityUnknownHint);
                }
            });
            if (from.Count == 0)
            {
                from = Abilities.All.Select(a => new OriginOption(a, BreakdownLabels.Ability(a))).ToList();
            }

            if (choose > from.Count)
            {
                AddError($"{path}.abilityBonuses.choose", Strings.PackCannotExceedAbilities);
            }

            abilities = new AbilityBonusChoice(choose, amount, from);
        }

        CantripChoice? cantrip = null;
        if (choices.Cantrip is { } cantripChoice)
        {
            var list = cantripChoice.SpellList?.Trim().ToLowerInvariant();
            cantrip = new CantripChoice(
                RequiredInt($"{path}.cantrip.choose", cantripChoice.Choose, 1, MaxOriginChoose) ?? 1,
                string.IsNullOrEmpty(list) ? ChoiceFilter.AnyList : list,
                Options($"{path}.cantrip.from", cantripChoice.From, IndexMaxLength));
        }

        FeatChoice? feats = null;
        if (choices.Feats is { } featChoice)
        {
            var featSet = Reference($"{path}.feats.setId", featChoice.SetId);
            if (featSet is not null && featSet != OptionSets.Feats)
            {
                _setReferences.Add(($"{path}.feats.setId", featSet));
            }

            feats = new FeatChoice(RequiredInt($"{path}.feats.choose", featChoice.Choose, 1, 1) ?? 1, featSet == OptionSets.Feats ? null : featSet);
        }

        var traitOptions = new List<TraitOptionChoice>();
        ForEach($"{path}.traitOptions", choices.TraitOptions, (traitPath, trait) =>
        {
            var key = RequiredText($"{traitPath}.key", trait.Key, IndexMaxLength);
            if (key.Length > 0 && !IndexPattern().IsMatch(key))
            {
                AddError($"{traitPath}.key", Strings.PackKeyLowercaseChars);
            }

            var name = RequiredText($"{traitPath}.name", trait.Name, NameMaxLength);
            var choose = RequiredInt($"{traitPath}.choose", trait.Choose, 1, MaxOriginChoose) ?? 1;
            var options = new List<TraitOption>();
            ForEach($"{traitPath}.options", trait.Options, (optionPath, option) =>
            {
                var index = RequiredText($"{optionPath}.index", option.Index, IndexMaxLength);
                if (index.Length > 0 && !IndexPattern().IsMatch(index))
                {
                    AddError($"{optionPath}.index", Strings.PackKeyLowercaseChars);
                }

                string? damageType = null;
                if (!string.IsNullOrWhiteSpace(option.DamageType))
                {
                    damageType = option.DamageType.Trim().ToLowerInvariant();
                    if (!KnownDamageType(damageType))
                    {
                        AddError($"{optionPath}.damageType", string.Format(Strings.PackDamageTypeUnknown, string.Join(", ", DamageTypeIndexes)));
                    }
                }

                options.Add(new TraitOption(index, RequiredText($"{optionPath}.name", option.Name, NameMaxLength), Paragraphs($"{optionPath}.description", option.Description))
                {
                    DamageType = damageType,
                    BreathWeapon = option.BreathWeapon is { } breath ? BreathWeapon($"{optionPath}.breathWeapon", breath) : null,
                    Localized = Nested(optionPath, option, option.Localized),
                });
            });
            if (options.Count == 0)
            {
                AddError($"{traitPath}.options", Strings.PackNeedsOption);
            }

            traitOptions.Add(new TraitOptionChoice(key, name, choose, options) { Localized = Nested(traitPath, trait, trait.Localized) });
        });

        return new RaceChoices
        {
            AbilityBonuses = abilities,
            Skills = GrantGroups($"{path}.skills", choices.Skills, GrantGroupKind.Skill),
            Languages = GrantGroups($"{path}.languages", choices.Languages, GrantGroupKind.Language),
            Tools = GrantGroups($"{path}.tools", choices.Tools, GrantGroupKind.Tool),
            Cantrip = cantrip,
            Feats = feats,
            TraitOptions = traitOptions,
        }.ToJson();
    }
}
