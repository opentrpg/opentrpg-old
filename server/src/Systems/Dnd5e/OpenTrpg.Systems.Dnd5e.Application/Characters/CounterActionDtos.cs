using System.Text.Json.Serialization;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog.Formulas;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CounterActionDto(string Key, string Name, string Counter, string Add, string Expr, int Min, int Max)
{
    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Timing { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? Resource { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public ElementUsesDto? Uses { get; init; }

    public static IReadOnlyList<CounterActionDto> ListFrom(Dnd5eCharacter character, CharacterSheet sheet, IReadOnlyList<CharacterResourceDto> resources)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        ArgumentNullException.ThrowIfNull(resources);
        return [.. sheet.CounterActions
            .Select(a => (Action: a, Value: CounterActionRolls.Evaluate(a, character, sheet)))
            .Where(a => a.Value is not null)
            .Select(a => new CounterActionDto(a.Action.Key, a.Action.Name, a.Action.Counter, a.Action.Add, a.Value!.Text, a.Value.Min, a.Value.Max)
            {
                Timing = a.Action.Timing?.ToString(),
                Resource = a.Action.ResourceKey,
                Uses = a.Action.ResourceKey is null ? null : Dnd5eRequirements.UsesOf(resources, ResourceSourceKinds.CounterAction, a.Action.Key),
            })];
    }
}

public sealed record CounterActionRequest(int? Value);

public sealed record CounterActionResultDto(string Key, string Counter, int Value, int Total, string Dice, CharacterDetailDto Character);

public static class CounterActionRolls
{
    public static FormulaValue? Evaluate(SheetCounterAction action, Dnd5eCharacter character, CharacterSheet sheet)
    {
        ArgumentNullException.ThrowIfNull(action);
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(sheet);
        var level = action.ClassIndex is { } classIndex
            ? character.Classes.FirstOrDefault(c => c.ClassIndex == classIndex)?.Level ?? 0
            : sheet.TotalLevel;
        var variables = PanelResolver.Context(sheet, action.ClassIndex ?? string.Empty, level, character);
        return CounterActionRule.Parse(action.Add)?.Evaluate(variables);
    }
}
