using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public IReadOnlyList<CharacterChoice> OriginChoices => [.. _choices.Where(c => c.IsOrigin).OrderBy(c => c.CreatedAt)];

    public CharacterChoice? OriginChoice(string key) => _choices.FirstOrDefault(c => c.IsOrigin && c.Key == key);

    public CharacterChoice RecordOriginChoice(string key, ChoiceSelection selection, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(selection);
        var normalized = RequireIndex(key, Strings.SheetLabelChoice);
        if (!OriginChoiceKeys.IsOrigin(normalized))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetChoiceNotOrigin, normalized));
        }

        RemoveOriginChoices(k => k == normalized);
        var choice = CharacterChoice.Create(Id, 0, null, normalized, selection, now);
        _choices.Add(choice);
        ApplyOriginChoiceEffects(choice);
        Touch(now);
        return choice;
    }

    public bool RemoveOriginChoices(Func<string, bool> keyMatches)
    {
        ArgumentNullException.ThrowIfNull(keyMatches);
        var removed = _choices.Where(c => c.IsOrigin && keyMatches(c.Key)).ToList();
        foreach (var choice in removed)
        {
            _choices.Remove(choice);
            var selection = choice.Selection;
            var source = OriginProficiencySource(choice.Key);
            foreach (var item in selection.Selected)
            {
                switch (selection.Kind)
                {
                    case OriginChoiceKeys.SkillKind:
                        RemoveOriginProficiency(ProficiencyType.Skill, item.Index, source);
                        break;
                    case OriginChoiceKeys.LanguageKind:
                        RemoveOriginProficiency(ProficiencyType.Language, item.Index, source);
                        break;
                    case OriginChoiceKeys.ToolKind:
                        RemoveOriginProficiency(ProficiencyType.Tool, item.Index, source);
                        break;
                    case OriginChoiceKeys.ArmorKind:
                        RemoveOriginProficiency(ProficiencyType.Armor, item.Index, source);
                        break;
                    case OriginChoiceKeys.WeaponKind:
                        RemoveOriginProficiency(ProficiencyType.Weapon, item.Index, source);
                        break;
                    case OriginChoiceKeys.SavingThrowKind:
                        RemoveOriginProficiency(ProficiencyType.SavingThrow, item.Index, source);
                        break;
                    case OriginChoiceKeys.CantripKind or OriginChoiceKeys.SpellKind:
                        if (!_choices.Any(c => c.IsOrigin
                                && c.Selection.Kind is OriginChoiceKeys.CantripKind or OriginChoiceKeys.SpellKind
                                && c.Selection.Selected.Any(s => s.Index == item.Index)))
                        {
                            RemoveSpell(item.Index, CharacterSpell.OriginClassIndex);
                        }

                        break;
                }
            }
        }

        return removed.Count > 0;
    }

    public void ReapplyOriginChoiceEffects()
    {
        foreach (var choice in _choices.Where(c => c.IsOrigin))
        {
            ApplyOriginChoiceEffects(choice);
        }
    }

    private void DropStaleOriginChoices(string? race, string? subrace, string? background)
    {
        if (race != RaceIndex)
        {
            RemoveOriginChoices(k => k.StartsWith(OriginChoiceKeys.RacePrefix, StringComparison.Ordinal));
        }
        else if (subrace != SubraceIndex)
        {
            RemoveOriginChoices(OriginChoiceKeys.IsSubrace);
        }

        if (background != BackgroundIndex)
        {
            RemoveOriginChoices(OriginChoiceKeys.IsBackground);
        }
    }

    private void ApplyOriginChoiceEffects(CharacterChoice choice)
    {
        var selection = choice.Selection;
        var source = OriginProficiencySource(choice.Key);
        foreach (var item in selection.Selected)
        {
            switch (selection.Kind)
            {
                case OriginChoiceKeys.SkillKind:
                    AddProficiency(ProficiencyType.Skill, item.Index, source);
                    break;
                case OriginChoiceKeys.LanguageKind:
                    AddProficiency(ProficiencyType.Language, item.Index, source);
                    break;
                case OriginChoiceKeys.ToolKind:
                    AddProficiency(ProficiencyType.Tool, item.Index, source);
                    break;
                case OriginChoiceKeys.ArmorKind:
                    AddProficiency(ProficiencyType.Armor, item.Index, source);
                    break;
                case OriginChoiceKeys.WeaponKind:
                    AddProficiency(ProficiencyType.Weapon, item.Index, source);
                    break;
                case OriginChoiceKeys.SavingThrowKind:
                    AddProficiency(ProficiencyType.SavingThrow, item.Index, source);
                    break;
                case OriginChoiceKeys.CantripKind or OriginChoiceKeys.SpellKind:
                    AddSpell(item.Index, CharacterSpell.OriginClassIndex, isPrepared: true, alwaysPrepared: true);
                    break;
            }
        }
    }
}
