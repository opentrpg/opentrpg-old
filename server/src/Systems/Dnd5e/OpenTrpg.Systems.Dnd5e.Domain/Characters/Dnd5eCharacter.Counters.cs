using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CharacterCounter(string Key, int Value, int? LastEventRound, DateTimeOffset LastEventAt)
{
    public IReadOnlyList<string> ResetOn { get; init; } = [];

    public int? IdleRounds { get; init; }
}

public sealed partial class Dnd5eCharacter
{
    public string CountersJson { get; private set; } = "[]";

    public IReadOnlyList<CharacterCounter> Counters
    {
        get
        {
            try
            {
                return JsonSerializer.Deserialize<List<CharacterCounter>>(CountersJson, JsonOptions) ?? [];
            }
            catch (JsonException)
            {
                return [];
            }
        }
    }

    public int CounterValue(string key) => Counters.FirstOrDefault(c => c.Key == key)?.Value ?? 0;

    public int AddToCounter(SheetCounter counter, int amount, int? round, DateTimeOffset now)
    {
        ArgumentNullException.ThrowIfNull(counter);
        return WriteCounter(counter, Math.Clamp(CounterValue(counter.Key) + Math.Max(0, amount), 0, counter.Cap), round, now);
    }

    public int SetCounter(SheetCounter counter, int value, int? round, DateTimeOffset now, string? label = null)
    {
        ArgumentNullException.ThrowIfNull(counter);
        if (value < 0 || value > counter.Cap)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetCounterValueRange, label ?? counter.Name, counter.Cap));
        }

        return WriteCounter(counter, value, round, now);
    }

    public bool ResetIdleCounters(int round, DateTimeOffset now)
    {
        var rows = Counters.ToList();
        var idle = rows.Where(c => c.Value > 0 && c.IdleRounds is { } limit && round - (c.LastEventRound is { } last && last <= round ? last : 1) >= limit).ToList();
        if (idle.Count == 0)
        {
            return false;
        }

        SaveCounters(rows.Select(c => idle.Contains(c) ? c with { Value = 0, LastEventRound = null } : c));
        Touch(now);
        return true;
    }

    public void ForgetCounterRounds(DateTimeOffset now)
    {
        var rows = Counters;
        if (rows.Any(c => c.LastEventRound is not null))
        {
            SaveCounters(rows.Select(c => c with { LastEventRound = null }));
            Touch(now);
        }
    }

    private int ResetCounters(IReadOnlySet<RechargeKind> kinds)
    {
        var rows = Counters.ToList();
        var reset = rows.Where(c => c.Value > 0 && c.ResetOn.Any(o => Enum.TryParse<RechargeKind>(o, out var kind) && kinds.Contains(kind))).ToList();
        if (reset.Count > 0)
        {
            SaveCounters(rows.Select(c => reset.Contains(c) ? c with { Value = 0, LastEventRound = null } : c));
        }

        return reset.Count;
    }

    private int WriteCounter(SheetCounter counter, int value, int? round, DateTimeOffset now)
    {
        var row = new CharacterCounter(counter.Key, value, round, now)
        {
            ResetOn = [.. counter.Reset.On.Select(o => o.ToString())],
            IdleRounds = counter.Reset.IdleRounds,
        };
        SaveCounters(Counters.Where(c => c.Key != counter.Key).Append(row));
        Touch(now);
        return value;
    }

    private void SaveCounters(IEnumerable<CharacterCounter> rows) =>
        CountersJson = JsonSerializer.Serialize(rows.OrderBy(c => c.Key, StringComparer.Ordinal).ToList(), JsonOptions);
}
