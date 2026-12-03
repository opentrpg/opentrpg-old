using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public bool RemoveLevelChoice(CharacterChoice choice, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(choice);
        if (choice.ClassIndex is not { } classIndex || !_choices.Remove(choice))
        {
            return false;
        }

        var selection = choice.Selection;
        foreach (var item in selection.Selected)
        {
            switch (selection.Kind)
            {
                case nameof(LevelChoiceKind.Expertise):
                    var type = FindProficiency(ProficiencyType.Skill, item.Index) is not null ? ProficiencyType.Skill : ProficiencyType.Tool;
                    if (FindProficiency(type, item.Index) is { Expertise: true } expert)
                    {
                        expert.Update(new ProficiencyEntry(expert.Type, expert.Key, false, expert.Source));
                    }

                    break;
                case nameof(LevelChoiceKind.Skill):
                    RemoveClassProficiency(ProficiencyType.Skill, item.Index);
                    break;
                case nameof(LevelChoiceKind.SavingThrow):
                    RemoveClassProficiency(ProficiencyType.SavingThrow, item.Index);
                    break;
                case nameof(LevelChoiceKind.Weapon):
                    RemoveClassProficiency(ProficiencyType.Weapon, item.Index);
                    break;
                case nameof(LevelChoiceKind.Language):
                    RemoveClassProficiency(ProficiencyType.Language, item.Index);
                    break;
                case nameof(LevelChoiceKind.Tool):
                    RemoveClassProficiency(ProficiencyType.Tool, item.Index);
                    break;
                case nameof(LevelChoiceKind.CantripsKnown) or nameof(LevelChoiceKind.SpellsKnown) or nameof(LevelChoiceKind.SpellbookSpells):
                    _spells.RemoveAll(s => s.SpellIndex == item.Index && s.ClassIndex == classIndex && !s.AlwaysPrepared);
                    break;
            }
        }

        Touch(now);
        return true;
    }

    private void RemoveClassProficiency(ProficiencyType type, string key)
    {
        if (FindProficiency(type, key) is { Source: ProficiencySource.Class } proficiency)
        {
            _proficiencies.Remove(proficiency);
        }
    }

    public IReadOnlyDictionary<(string ClassIndex, int Level), int> HitPointRolls() =>
        _choices
            .Where(c => c.Key == CharacterChoice.HitPointsKey)
            .Where(c => c.ClassIndex is not null)
            .Select(c => (ClassIndex: c.ClassIndex!, c.Level, Roll: c.Selection.Roll))
            .Where(c => c.Roll is > 0)
            .GroupBy(c => (c.ClassIndex, c.Level))
            .ToDictionary(g => g.Key, g => g.Last().Roll!.Value);

    public IReadOnlyList<ActivePick> ActivePicks()
    {
        var result = new List<ActivePick>();
        foreach (var group in _choices.Where(c => c.Key != CharacterChoice.HitPointsKey).GroupBy(c => (c.ClassIndex, c.Key)))
        {
            var active = new List<ActivePick>();
            foreach (var choice in group.OrderBy(c => c.Level).ThenBy(c => c.CreatedAt))
            {
                var selection = choice.Selection;
                foreach (var replaced in selection.Replaced)
                {
                    active.RemoveAll(p => p.Item.Index == replaced.Index);
                }

                active.AddRange(selection.Selected.Select(item => new ActivePick(choice.ClassIndex, choice.Key, choice.Level, selection.Kind, selection.SetId, item)));
                if (selection.Feat is { } feat)
                {
                    active.Add(new ActivePick(choice.ClassIndex, choice.Key, choice.Level, selection.Kind, selection.SetId ?? OptionSets.Feats, feat));
                }
            }

            result.AddRange(active);
        }

        return result;
    }
}
