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
    public bool AddGrantedOption(string classIndex, int level, ChoiceItem option, string setId, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(option);
        if (ActivePicks().Any(p => p.Item.Index == option.Index))
        {
            return false;
        }

        RecordChoice(
            Math.Clamp(level, AbilityRules.MinLevel, AbilityRules.MaxLevel),
            classIndex,
            CharacterChoice.GrantedKey,
            new ChoiceSelection { Kind = CharacterChoice.GrantedKind, Name = Strings.SheetGrantedOption, SetId = setId, Selected = [option] },
            now);
        return true;
    }

    public IReadOnlyList<string> RemoveGrantedOptions(Func<string, bool> indexMatches, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(indexMatches);
        var removed = _choices
            .Where(c => c.Key == CharacterChoice.GrantedKey && c.Selection.Selected.Any(i => indexMatches(i.Index)))
            .ToList();
        foreach (var choice in removed)
        {
            _choices.Remove(choice);
        }

        if (removed.Count > 0)
        {
            Touch(now);
        }

        return removed.SelectMany(c => c.Selection.Selected.Select(i => i.Index)).ToList();
    }

    public bool AddProficiency(ProficiencyType type, string key, ProficiencySource source)
    {
        var normalized = RequireIndex(key, Strings.SheetLabelProficiency);
        if (FindProficiency(type, normalized) is not null)
        {
            return false;
        }

        _proficiencies.Add(CharacterProficiency.Create(Id, new ProficiencyEntry(type, normalized, false, source)));
        return true;
    }

    public bool RemoveReplacedProficiency(ProficiencyType type, string key, ProficiencySource source)
    {
        if (FindProficiency(type, key) is not { } proficiency || proficiency.Source != source || proficiency.Expertise)
        {
            return false;
        }

        _proficiencies.Remove(proficiency);
        return true;
    }

    public bool GrantExpertise(ProficiencyType type, string key)
    {
        if (type is not (ProficiencyType.Skill or ProficiencyType.Tool) || FindProficiency(type, key) is not { } proficiency)
        {
            return false;
        }

        proficiency.Update(new ProficiencyEntry(proficiency.Type, proficiency.Key, true, proficiency.Source));
        return true;
    }

    public CharacterProficiency? FindProficiency(ProficiencyType type, string key) =>
        _proficiencies.FirstOrDefault(p => p.Type == type && (p.Key == key || p.Key == $"skill-{key}" || $"skill-{p.Key}" == key || ProficiencySlug(p.Key) == ProficiencySlug(key)));

    public bool AddSpell(string spellIndex, string classIndex, bool isPrepared, bool alwaysPrepared)
    {
        var spell = RequireIndex(spellIndex, Strings.SheetLabelSpell);
        var characterClass = RequireIndex(classIndex, Strings.SheetLabelClass);
        var existing = _spells.FirstOrDefault(s => s.SpellIndex == spell && s.ClassIndex == characterClass);
        if (existing is null)
        {
            _spells.Add(CharacterSpell.Create(Id, new SpellEntry(spell, characterClass, isPrepared || alwaysPrepared, alwaysPrepared)));
            return true;
        }

        if (alwaysPrepared && !existing.AlwaysPrepared)
        {
            existing.Update(new SpellEntry(spell, characterClass, true, true));
            return true;
        }

        return false;
    }

    public bool RemoveSpell(string spellIndex, string classIndex) =>
        _spells.RemoveAll(s => s.SpellIndex == spellIndex && s.ClassIndex == classIndex) > 0;

    public void RaiseHitPointsMaxOverride(int amount)
    {
        var current = _overrides.FirstOrDefault(o => o.Field == OverrideFields.HitPointsMax);
        if (current is null)
        {
            return;
        }

        var value = current.Value + amount;
        OverrideFields.Validate(OverrideFields.HitPointsMax, value);
        current.Update(new OverrideEntry(current.Field, value, current.Note));
    }

    public void GainHitPoints(int amount, int maxHp, DateTimeOffset now)
    {
        var max = Math.Max(0, maxHp);
        HitPointsCurrent = Status == CharacterStatus.Draft ? max : IsDead ? 0 : Math.Min(max, HitPointsCurrent + Math.Max(0, amount));
        Touch(now);
    }

    private static string ProficiencySlug(string key) =>
        new string(key.Trim().ToLowerInvariant().Where(char.IsLetterOrDigit).ToArray()).Replace("skill", string.Empty, StringComparison.Ordinal);

    private void ClearStaleLevelUp()
    {
        if (PendingLevelUpTo is { } target && TotalLevel >= target)
        {
            ClearLevelUp();
        }
    }

    private void ClearLevelUp()
    {
        PendingLevelUpTo = null;
        LevelGrantedByUserId = null;
        LevelGrantedAt = null;
    }
}
