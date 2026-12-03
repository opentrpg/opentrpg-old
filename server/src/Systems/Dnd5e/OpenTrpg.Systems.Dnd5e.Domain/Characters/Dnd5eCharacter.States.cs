using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public sealed record CharacterState(string Key, string ClassIndex, int? Rounds);

public sealed partial class Dnd5eCharacter
{
    public const int MaxStates = 20;

    public IReadOnlyList<CharacterState> States =>
        JsonSerializer.Deserialize<List<CharacterState>>(StatesJson, JsonOptions) ?? [];

    public bool HasState(string key) => States.Any(s => s.Key == key);

    public void StartState(string key, string classIndex, int? rounds, IReadOnlyList<string> clears, DateTimeOffset now)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(key);
        ArgumentNullException.ThrowIfNull(clears);
        var states = States.Where(s => s.Key != key && !clears.Contains(s.Key, StringComparer.Ordinal)).Take(MaxStates - 1).ToList();
        states.Add(new CharacterState(key, classIndex, rounds));
        StatesJson = JsonSerializer.Serialize(states, JsonOptions);
        Touch(now);
    }

    public void EndState(string key, DateTimeOffset now)
    {
        StatesJson = JsonSerializer.Serialize(States.Where(s => s.Key != key).ToList(), JsonOptions);
        Touch(now);
    }

    private void ClearStates() => StatesJson = "[]";
}
