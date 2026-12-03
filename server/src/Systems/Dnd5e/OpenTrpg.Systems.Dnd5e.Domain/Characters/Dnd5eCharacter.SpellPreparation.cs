using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed partial class Dnd5eCharacter
{
    public bool SpellPreparationPending { get; private set; }

    public SpellPreparationReason? SpellPreparationReason { get; private set; }

    public void RequireSpellPreparation(SpellPreparationReason reason, DateTimeOffset now)
    {
        if (!Enum.IsDefined(reason))
        {
            throw new ArgumentOutOfRangeException(nameof(reason), reason, "Unknown spell preparation reason.");
        }

        SpellPreparationPending = true;
        SpellPreparationReason = reason;
        Touch(now);
    }

    public bool CompleteSpellPreparation(DateTimeOffset now)
    {
        if (!SpellPreparationPending)
        {
            return false;
        }

        SpellPreparationPending = false;
        SpellPreparationReason = null;
        Touch(now);
        return true;
    }

    public void LongRest(CharacterSheet sheet, DateTimeOffset now, IDiceRoller? dice = null)
    {
        ArgumentNullException.ThrowIfNull(sheet);
        LongRest(sheet.HitPointsMax, now, sheet.RecoversAllHitDice, dice);
        if (sheet.PreparingClasses.Count > 0)
        {
            RequireSpellPreparation(Characters.SpellPreparationReason.LongRest, now);
        }
    }

    public void SetPreparedSpells(
        string classIndex,
        IReadOnlyCollection<string> spellIndexes,
        Func<string, bool> isPreparable,
        bool keepUnprepared,
        DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(spellIndexes);
        ArgumentNullException.ThrowIfNull(isPreparable);
        var characterClass = RequireIndex(classIndex, Strings.SheetLabelClass);
        if (!_classes.Any(c => c.ClassIndex == characterClass))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCharacterLacksClass, characterClass));
        }

        var wanted = spellIndexes.Select(s => RequireIndex(s, Strings.SheetLabelSpell)).ToHashSet(StringComparer.Ordinal);
        foreach (var spell in _spells.Where(s => s.ClassIndex == characterClass && !s.AlwaysPrepared && isPreparable(s.SpellIndex)).ToList())
        {
            if (wanted.Contains(spell.SpellIndex))
            {
                spell.Update(new SpellEntry(spell.SpellIndex, characterClass, true));
            }
            else if (keepUnprepared)
            {
                spell.Update(new SpellEntry(spell.SpellIndex, characterClass, false));
            }
            else
            {
                _spells.Remove(spell);
            }
        }

        foreach (var spellIndex in wanted.Where(w => !_spells.Any(s => s.ClassIndex == characterClass && s.SpellIndex == w)))
        {
            _spells.Add(CharacterSpell.Create(Id, new SpellEntry(spellIndex, characterClass, true)));
        }

        Touch(now);
    }
}
