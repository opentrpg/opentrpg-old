using System.Text.Json;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    private static void EnsureHpModeConsistent(HpMode mode, IEnumerable<string> overrideFields)
    {
        if (!Enum.IsDefined(mode))
        {
            throw DomainException.RuleViolation(Strings.SheetHpModeInvalid);
        }

        if (mode == HpMode.Manual && !overrideFields.Contains(OverrideFields.HitPointsMax, StringComparer.Ordinal))
        {
            throw DomainException.RuleViolation(Strings.SheetManualHpModeNeedsOverride);
        }
    }

    private static void ValidateSlotLevel(int level)
    {
        if (level is < SpellSlotState.PactLevel or > 9)
        {
            throw DomainException.RuleViolation(Strings.SheetSlotLevelRange);
        }
    }

    private static void ValidateAmount(int amount)
    {
        if (amount < 1)
        {
            throw DomainException.RuleViolation(Strings.SheetAmountAtLeastOne);
        }
    }

    private void ApplyBaseAbilities(AbilityScores abilities)
    {
        BaseStr = abilities.Str;
        BaseDex = abilities.Dex;
        BaseCon = abilities.Con;
        BaseInt = abilities.Int;
        BaseWis = abilities.Wis;
        BaseCha = abilities.Cha;
    }

    private void ApplyClasses(List<ClassEntry> classes)
    {
        _classes.RemoveAll(c => !classes.Any(e => e.ClassIndex == c.ClassIndex));

        _choices.RemoveAll(c => c.ClassIndex is not null && !classes.Any(e => e.ClassIndex == c.ClassIndex));
        for (var order = 0; order < classes.Count; order++)
        {
            var entry = classes[order];
            var existing = _classes.FirstOrDefault(c => c.ClassIndex == entry.ClassIndex);
            if (existing is null)
            {
                _classes.Add(CharacterClassLevel.Create(Id, entry, order));
            }
            else
            {
                existing.Update(entry, order);
            }
        }

        var used = HitDiceUsed
            .Where(u => classes.Any(c => c.ClassIndex == u.Key))
            .ToDictionary(u => u.Key, u => Math.Min(u.Value, classes.First(c => c.ClassIndex == u.Key).Level), StringComparer.Ordinal);
        SetHitDiceUsed(used);
        ClearStaleLevelUp();
    }

    private void ApplyProficiencies(List<ProficiencyEntry> proficiencies)
    {
        _proficiencies.RemoveAll(p => !proficiencies.Any(e => e.Type == p.Type && e.Key == p.Key));
        foreach (var entry in proficiencies)
        {
            var existing = _proficiencies.FirstOrDefault(p => p.Type == entry.Type && p.Key == entry.Key);
            if (existing is null)
            {
                _proficiencies.Add(CharacterProficiency.Create(Id, entry));
            }
            else
            {
                existing.Update(entry);
            }
        }
    }

    private void ApplySpells(List<SpellEntry> spells)
    {
        _spells.RemoveAll(s => !spells.Any(e => e.SpellIndex == s.SpellIndex && e.ClassIndex == s.ClassIndex));
        foreach (var entry in spells)
        {
            var existing = _spells.FirstOrDefault(s => s.SpellIndex == entry.SpellIndex && s.ClassIndex == entry.ClassIndex);
            if (existing is null)
            {
                _spells.Add(CharacterSpell.Create(Id, entry));
            }
            else
            {
                existing.Update(entry);
            }
        }
    }

    private void ApplyOverrides(List<OverrideEntry> overrides)
    {
        _overrides.RemoveAll(o => !overrides.Any(e => e.Field == o.Field));
        foreach (var entry in overrides)
        {
            var existing = _overrides.FirstOrDefault(o => o.Field == entry.Field);
            if (existing is null)
            {
                _overrides.Add(CharacterOverride.Create(Id, entry));
            }
            else
            {
                existing.Update(entry);
            }
        }
    }

    private void SetHitDiceUsed(Dictionary<string, int> used) =>
        HitDiceUsedJson = JsonSerializer.Serialize(used.Where(u => u.Value > 0).ToDictionary(u => u.Key, u => u.Value), JsonOptions);

    private SpellSlotState GetOrCreateSlot(int level)
    {
        var slot = _spellSlots.FirstOrDefault(s => s.Level == level);
        if (slot is null)
        {
            slot = SpellSlotState.Create(Id, level);
            _spellSlots.Add(slot);
        }

        return slot;
    }

    private CharacterResource FindResource(Guid resourceId) =>
        _resources.FirstOrDefault(r => r.Id == resourceId) ?? throw DomainException.NotFound(Strings.SheetResourceNotFound);
}
