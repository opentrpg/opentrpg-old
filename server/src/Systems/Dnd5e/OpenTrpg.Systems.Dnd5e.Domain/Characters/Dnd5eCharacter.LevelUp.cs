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
    private readonly List<CharacterChoice> _choices = [];

    public IReadOnlyCollection<CharacterChoice> Choices => _choices;

    public int? PendingLevelUpTo { get; private set; }

    public Guid? LevelGrantedByUserId { get; private set; }

    public DateTimeOffset? LevelGrantedAt { get; private set; }

    public bool GrantLevelUp(Guid grantedByUserId, DateTimeOffset now)
    {
        if (PendingLevelUpTo is not null || TotalLevel >= AbilityRules.MaxLevel)
        {
            return false;
        }

        PendingLevelUpTo = TotalLevel + 1;
        LevelGrantedByUserId = grantedByUserId;
        LevelGrantedAt = now;
        Touch(now);
        return true;
    }

    public bool RevokeLevelUp(DateTimeOffset now)
    {
        if (PendingLevelUpTo is null)
        {
            return false;
        }

        ClearLevelUp();
        Touch(now);
        return true;
    }

    public IReadOnlyDictionary<string, int> ClampHitDiceToRemaining(IReadOnlyDictionary<string, int> requested)
    {
        ArgumentNullException.ThrowIfNull(requested);
        return requested
            .Select(e => (e.Key, Count: Math.Min(Math.Max(0, e.Value), HitDiceRemaining(e.Key))))
            .Where(e => e.Count > 0)
            .ToDictionary(e => e.Key, e => e.Count, StringComparer.Ordinal);
    }

    public int LevelUpTarget(bool actorIsDm)
    {
        if (TotalLevel >= AbilityRules.MaxLevel)
        {
            throw DomainException.Conflict(string.Format(Strings.SheetAlreadyMaxLevel, AbilityRules.MaxLevel));
        }

        if (PendingLevelUpTo is null && !actorIsDm)
        {
            throw DomainException.Conflict(Strings.SheetLevelUpNotGranted);
        }

        return TotalLevel + 1;
    }

    public CharacterClassLevel AdvanceClass(string classIndex, DateTimeOffset now)
    {
        var index = RequireIndex(classIndex, Strings.SheetLabelClass);
        if (TotalLevel >= AbilityRules.MaxLevel)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetTotalLevelExceeded, AbilityRules.MaxLevel));
        }

        var existing = _classes.FirstOrDefault(c => c.ClassIndex == index);
        if (existing is null)
        {
            existing = CharacterClassLevel.Create(Id, new ClassEntry(index, null, 1), _classes.Count == 0 ? 0 : _classes.Max(c => c.Order) + 1);
            _classes.Add(existing);
        }
        else
        {
            existing.Update(new ClassEntry(existing.ClassIndex, existing.SubclassIndex, existing.Level + 1), existing.Order);
        }

        ClearStaleLevelUp();
        Touch(now);
        return existing;
    }

    public void SetSubclass(string classIndex, string subclassIndex, DateTimeOffset now)
    {
        var entry = _classes.FirstOrDefault(c => c.ClassIndex == classIndex)
            ?? throw DomainException.RuleViolation(string.Format(Strings.SheetCharacterLacksClass, classIndex));
        entry.Update(new ClassEntry(entry.ClassIndex, RequireIndex(subclassIndex, Strings.SheetLabelSubclass), entry.Level), entry.Order);
        Touch(now);
    }

    public CharacterChoice RecordChoice(int level, string classIndex, string key, ChoiceSelection selection, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(selection);
        if (level is < AbilityRules.MinLevel or > AbilityRules.MaxLevel)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetClassLevelRange, AbilityRules.MinLevel, AbilityRules.MaxLevel));
        }

        var choice = CharacterChoice.Create(Id, level, RequireIndex(classIndex, Strings.SheetLabelClass), RequireIndex(key, Strings.SheetLabelChoice), selection, now);
        _choices.Add(choice);
        Touch(now);
        return choice;
    }

    public CharacterChoice? LevelChoice(string classIndex, int level, string key) =>
        _choices.FirstOrDefault(c => c.ClassIndex == classIndex && c.Level == level && c.Key == key);
}
