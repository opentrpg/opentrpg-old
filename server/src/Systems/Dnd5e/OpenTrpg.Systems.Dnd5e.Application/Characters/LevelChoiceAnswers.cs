using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public static partial class LevelChoiceAnswers
{
    public sealed record Answer(string Key, List<string> Selected, List<string> Replaced, Dictionary<string, int>? Asi, string? Feat, string? Ability, List<string>? RemovedSavingThrows = null);

    public static Answer Empty(string key) => new(key, [], [], null, null, null);

    public static Dictionary<string, Answer> Parse(IReadOnlyList<LevelUpChoiceAnswer> choices)
    {
        var result = new Dictionary<string, Answer>(StringComparer.Ordinal);
        foreach (var choice in choices)
        {
            var key = choice?.Key?.Trim();
            if (string.IsNullOrEmpty(key))
            {
                throw AppException.Validation("choices", Strings.CharChoiceKeyRequired);
            }

            if (result.ContainsKey(key))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharChoiceDuplicate, key));
            }

            var replaced = (choice!.Replaced ?? []).Select(r => LevelUpPlanner.NormalizeIndex(r ?? string.Empty)).ToList();
            var selected = choice.Selected;
            switch (selected.ValueKind)
            {
                case JsonValueKind.Undefined or JsonValueKind.Null:
                    result[key] = new Answer(key, [], replaced, null, null, null);
                    break;
                case JsonValueKind.Array:
                    var picks = new List<string>();
                    foreach (var element in selected.EnumerateArray())
                    {
                        if (element.ValueKind != JsonValueKind.String || string.IsNullOrWhiteSpace(element.GetString()))
                        {
                            throw AppException.Validation("choices", string.Format(Strings.CharChoiceOnlyTexts, key));
                        }

                        picks.Add(LevelUpPlanner.NormalizeIndex(element.GetString()!));
                    }

                    result[key] = new Answer(key, picks, replaced, null, null, null);
                    break;
                case JsonValueKind.Object:
                    result[key] = ParseImprovement(key, selected, replaced);
                    break;
                default:
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceSelectedInvalid, key));
            }
        }

        return result;
    }

    private static Answer ParseImprovement(string key, JsonElement selected, List<string> replaced)
    {
        Dictionary<string, int>? asi = null;
        string? feat = null;
        string? ability = null;
        List<string>? removed = null;
        foreach (var property in selected.EnumerateObject())
        {
            switch (property.Name.ToLowerInvariant())
            {
                case "asi" when property.Value.ValueKind == JsonValueKind.Object:
                    asi = new Dictionary<string, int>(StringComparer.Ordinal);
                    foreach (var score in property.Value.EnumerateObject())
                    {
                        if (score.Value.ValueKind != JsonValueKind.Number || !score.Value.TryGetInt32(out var amount))
                        {
                            throw AppException.Validation("choices", Strings.CharChoiceAsiOnlyNumbers);
                        }

                        var name = score.Name.Trim().ToLowerInvariant();
                        asi[name] = asi.GetValueOrDefault(name) + amount;
                    }

                    break;
                case "feat" when property.Value.ValueKind == JsonValueKind.String:
                    feat = property.Value.GetString()?.Trim();
                    break;
                case "ability" when property.Value.ValueKind is JsonValueKind.String or JsonValueKind.Null:
                    ability = property.Value.GetString()?.Trim().ToLowerInvariant();
                    break;
                case "removedsavingthrows" when property.Value.ValueKind == JsonValueKind.Array:
                    removed = property.Value.EnumerateArray()
                        .Select(e => e.ValueKind == JsonValueKind.String ? e.GetString()?.Trim().ToLowerInvariant() ?? string.Empty : string.Empty)
                        .ToList();
                    break;
                default:
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceUnknownField, key, property.Name));
            }
        }

        return new Answer(key, [], replaced, asi, string.IsNullOrEmpty(feat) ? null : feat, string.IsNullOrEmpty(ability) ? null : ability, removed);
    }

    public static void EnsureOptionsPickedOnce(List<(PlannedChoice Choice, ChoiceSelection Selection)> resolved, Dictionary<string, Answer> answers)
    {
        var picked = new HashSet<string>(StringComparer.Ordinal);
        foreach (var (choice, _) in resolved)
        {
            var answer = answers[choice.Rule.Key];
            var picks = answer.Feat is { } feat ? [.. answer.Selected, feat] : answer.Selected;
            foreach (var option in picks.Select(p => choice.Options.FirstOrDefault(o => o.Index == p)).OfType<PlannedOption>())
            {
                if (option.Definition is { Repeatable: false } && !picked.Add(option.Index))
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceOptionOnce, choice.Shown(option)));
                }
            }
        }
    }
}
