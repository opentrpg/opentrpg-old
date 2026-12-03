using System.Text.Json;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed class CharacterResource
{
    public const int NameMaxLength = 100;
    public const int MaxUses = 999;

    private CharacterResource()
    {
    }

    public Guid Id { get; init; } = Guid.NewGuid();

    public Guid CharacterId { get; private set; }

    public string? Key { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public int Max { get; private set; }

    public int Used { get; private set; }

    public RechargeKind Recharge { get; private set; }

    public bool IsAuto { get; private set; }

    public string? Regain { get; private set; }

    public int Remaining => Math.Max(0, Max - Used);

    public int? RollDie { get; private set; }

    public int? RollCount { get; private set; }

    public RestKind? RollRest { get; private set; }

    public string RollsJson { get; private set; } = "[]";

    public bool RollsPending { get; private set; }

    public RollOnRest? RollOnRest =>
        RollDie is { } die && RollCount is { } count && RollRest is { } rest ? new RollOnRest(die, count, rest) : null;

    public IReadOnlyList<int> Rolls => JsonSerializer.Deserialize<List<int>>(RollsJson) ?? [];

    internal static CharacterResource CreateAuto(Guid characterId, ResourceTemplate template)
    {
        var resource = new CharacterResource
        {
            CharacterId = characterId,
            Key = template.Key,
            Name = template.Name,
            Max = template.Max,
            Recharge = template.Recharge,
            Regain = template.Regain,
            IsAuto = true,
        };
        resource.SetRollOnRest(template.RollOnRest);
        return resource;
    }

    internal static CharacterResource CreateManual(Guid characterId, string name, int max, RechargeKind recharge) => new()
    {
        CharacterId = characterId,
        Name = name,
        Max = max,
        Recharge = recharge,
    };

    internal void UpdateFromTemplate(ResourceTemplate template)
    {
        Name = template.Name;
        Max = template.Max;
        Recharge = template.Recharge;
        Regain = template.Regain;
        Used = Math.Min(Used, Max);
        SetRollOnRest(template.RollOnRest);
    }

    internal void AfterRest(RestKind kind)
    {
        if (RollOnRest is { } roll && roll.RollsAfter(kind))
        {
            RollsJson = "[]";
            RollsPending = true;
        }
    }

    internal void RecordRolls(IReadOnlyList<int> values)
    {
        if (RollOnRest is not { } roll)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceNoRestRolls, Name));
        }

        if (values.Count != roll.Count)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceRestRollsExact, Name, roll.Count, (roll.Count == 1 ? Strings.SheetRollSingular : Strings.SheetRollPlural), roll.Dice));
        }

        if (values.Any(v => v < 1 || v > roll.Die))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceRestRollRange, roll.Dice, roll.Die));
        }

        RollsJson = JsonSerializer.Serialize(values);
        RollsPending = false;
    }

    internal void UseRoll(int value)
    {
        var rolls = Rolls.ToList();
        if (!rolls.Remove(value))
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetResourceRollNotStored, Name, value));
        }

        RollsJson = JsonSerializer.Serialize(rolls);
        SetUsed(Math.Min(Max, Used + 1));
    }

    private void SetRollOnRest(RollOnRest? roll)
    {
        if (roll is null)
        {
            RollDie = null;
            RollCount = null;
            RollRest = null;
            RollsJson = "[]";
            RollsPending = false;
            return;
        }

        var changed = RollDie != roll.Die || RollCount != roll.Count;
        RollDie = roll.Die;
        RollCount = roll.Count;
        RollRest = roll.Rest;
        if (changed)
        {
            RollsJson = "[]";
            RollsPending = true;
        }
    }

    internal void SetUsed(int used) => Used = used;
}
