using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private string Grants(string path, PackGrantsJson grants, bool origin = false)
    {
        var skills = new List<string>();
        ForEachText($"{path}.skills", grants.Skills, (skillPath, skill) =>
        {
            var key = skill.ToLowerInvariant();
            if (_skills.ContainsKey(key))
            {
                skills.Add(key);
            }
            else
            {
                AddError(skillPath, string.Format(Strings.PackSkillUnknownAnimal, skill));
            }
        });

        var cantrips = new List<string>();
        ForEachText($"{path}.cantrips", grants.Cantrips, (cantripPath, cantrip) =>
        {
            if (Reference(cantripPath, cantrip) is { } index)
            {
                cantrips.Add(index);
                _spellReferences.Add((cantripPath, index));
            }
        });

        var spells = new List<object>();
        ForEach($"{path}.spells", grants.Spells, (spellPath, spell) =>
        {
            var index = Reference($"{spellPath}.index", spell.Index);
            var minLevel = OptionalInt($"{spellPath}.minLevel", spell.MinLevel, 1, 20);
            var uses = Uses($"{spellPath}.uses", spell.Uses);

            if (index is null)
            {
                AddError($"{spellPath}.index", Strings.PackRequiredField);
                return;
            }

            var atWill = spell.AtWill == true;
            if (atWill && uses is not null)
            {
                AddError($"{spellPath}.atWill", Strings.PackGrantedSpellAtWillWithUses);
            }

            _spellReferences.Add(($"{spellPath}.index", index));
            spells.Add(atWill ? new { index, minLevel, uses, atWill } : new { index, minLevel, uses });
        });

        string? spellcastingAbility = null;
        var ability = grants.SpellcastingAbility?.Trim().ToLowerInvariant();
        if (string.IsNullOrEmpty(ability))
        {
            if (origin && spells.Count + cantrips.Count > 0)
            {
                AddError($"{path}.spellcastingAbility", Strings.PackSpellcastingAbilityRequired);
            }
        }
        else if (!Abilities.IsValid(ability))
        {
            AddError($"{path}.spellcastingAbility", Strings.PackAbilityUnknownHint);
        }
        else
        {
            spellcastingAbility = ability;
        }

        var savingThrows = new List<string>();
        ForEachText($"{path}.savingThrows", grants.SavingThrows, (savePath, save) =>
        {
            var key = save.ToLowerInvariant();
            if (Abilities.IsValid(key))
            {
                savingThrows.Add(key);
            }
            else
            {
                AddError(savePath, Strings.PackAbilityUnknownHint);
            }
        });

        var options = new List<string>();
        ForEachText($"{path}.options", grants.Options, (optionPath, value) =>
        {
            if (origin)
            {
                AddError(optionPath, Strings.PackNoChoicesForRaces);
            }
            else if (Reference(optionPath, value) is { } index && !options.Contains(index))
            {
                options.Add(index);
                _optionReferences.Add((optionPath, null, index));
            }
        });

        var result = new Dictionary<string, object?>
        {
            ["skills"] = skills,
            ["cantrips"] = cantrips,
            ["spells"] = spells,
            ["options"] = options,
            ["armor"] = TextList($"{path}.armor", grants.Armor, 50, ShortTextMaxLength).Select(a => ProficiencyKeys.NormalizeArmor(a) ?? a).ToList(),
            ["weapons"] = TextList($"{path}.weapons", grants.Weapons, 50, ShortTextMaxLength).Select(ProficiencyKeys.NormalizeWeapon).ToList(),
            ["tools"] = TextList($"{path}.tools", grants.Tools, 50, ShortTextMaxLength),
            ["languages"] = TextList($"{path}.languages", grants.Languages, 50, ShortTextMaxLength),
            ["savingThrows"] = savingThrows,
            ["spellcastingAbility"] = spellcastingAbility,
        };
        SheetGrants(path, grants, result);
        if (grants.IgnoreArmorStrength == true)
        {
            result["ignoreArmorStrength"] = true;
        }

        return LevelChoiceJson.Serialize(result);
    }

    private string? NaturalWeaponDice(string path, string? value)
    {
        var dice = value?.Replace(" ", string.Empty, StringComparison.Ordinal);
        if (string.IsNullOrEmpty(dice))
        {
            return null;
        }

        if (dice.Length > Dnd5eItemLimits.DiceMaxLength || !NaturalDicePattern().IsMatch(dice))
        {
            AddError(path, Strings.PackDiceInvalid);
            return null;
        }

        return dice;
    }

    [System.Text.RegularExpressions.GeneratedRegex(@"^(\d{1,2}d(4|6|8|10|12|20)|\d{1,2})$")]
    private static partial System.Text.RegularExpressions.Regex NaturalDicePattern();
}
