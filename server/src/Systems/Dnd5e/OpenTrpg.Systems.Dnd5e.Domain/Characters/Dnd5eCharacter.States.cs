using System.Text.Json;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Systems.Dnd5e.Domain.Resources;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CharacterState(string Key, string ClassIndex, int? Rounds)
{
    public const int TargetMaxLength = 100;

    public string? Target { get; init; }

    public string? EndsOn { get; init; }
}

public sealed partial class Dnd5eCharacter
{
    public const int MaxStates = 20;

    public IReadOnlyList<CharacterState> States =>
        JsonSerializer.Deserialize<List<CharacterState>>(StatesJson, JsonOptions) ?? [];

    public bool HasState(string key) => States.Any(s => s.Key == key);

    public CharacterState? StateOf(string key) => States.FirstOrDefault(s => s.Key == key);

    public void StartState(string key, string classIndex, int? rounds, IReadOnlyList<string> clears, DateTimeOffset now, string? endsOn = null, string? target = null)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(key);
        ArgumentNullException.ThrowIfNull(clears);
        var named = target?.Trim();
        if (target is not null && named!.Length is 0 or > CharacterState.TargetMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.SheetStateTargetLength, CharacterState.TargetMaxLength));
        }

        var states = States.Where(s => s.Key != key && !clears.Contains(s.Key, StringComparer.Ordinal)).Take(MaxStates - 1).ToList();
        states.Add(new CharacterState(key, classIndex, rounds) { EndsOn = endsOn, Target = named });
        StatesJson = JsonSerializer.Serialize(states, JsonOptions);
        Touch(now);
    }

    public void EndState(string key, DateTimeOffset now)
    {
        StatesJson = JsonSerializer.Serialize(States.Where(s => s.Key != key).ToList(), JsonOptions);
        Touch(now);
    }

    public bool EndStatesOn(string endsOn, DateTimeOffset now)
    {
        var kept = States.Where(s => s.EndsOn != endsOn).ToList();
        if (kept.Count == States.Count)
        {
            return false;
        }

        StatesJson = JsonSerializer.Serialize(kept, JsonOptions);
        Touch(now);
        return true;
    }

    private void ClearStates() => StatesJson = "[]";
}
