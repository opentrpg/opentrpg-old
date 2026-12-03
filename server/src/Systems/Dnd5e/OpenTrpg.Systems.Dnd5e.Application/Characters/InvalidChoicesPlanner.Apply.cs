using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class InvalidChoicesPlanner
{
    public async Task<IReadOnlyList<string>> ApplyAsync(
        Dnd5eCharacter character,
        IReadOnlyList<PlannedReplacement> replacements,
        IReadOnlyList<LevelUpChoiceAnswer> answers,
        DateTimeOffset now,
        CancellationToken cancellationToken = default)
    {
        var resolved = new List<(InvalidChoice Invalid, ChoiceItem? Selected, string? Ability)>();
        foreach (var replacement in replacements)
        {
            var key = replacement.Choice.Rule.Key;
            var answer = answers.FirstOrDefault(a => a?.Key?.Trim() == key);
            var (index, ability) = answer is null ? (null, null) : Parse(replacement, answer.Selected);
            if (index is null)
            {
                if (replacement.Choice.Required > 0)
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharChoiceMissing, replacement.Choice.ShownName));
                }

                resolved.Add((replacement.Invalid, null, null));
                continue;
            }

            var option = replacement.Choice.Option(index)
                ?? throw AppException.Validation("choices", string.Format(Strings.CharChoiceNotAnOption, index, replacement.Choice.ShownName));
            if (!option.Eligible)
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOptionRequirementsNotMet, replacement.Choice.Shown(option), option.Reason));
            }

            string? raised = null;
            if (replacement.Invalid.IsFeat && option.Definition?.AbilityIncrease is { } increase)
            {
                raised = ability ?? (increase.From.Count == 1 ? increase.From[0] : null);
                if (raised is null || !Abilities.IsValid(raised) || (increase.From.Count > 0 && !increase.From.Contains(raised, StringComparer.Ordinal)))
                {
                    throw AppException.Validation("choices", string.Format(Strings.CharFeatPickAbility, replacement.Choice.Shown(option), (increase.From.Count == 0 ? Strings.CharWordAny : string.Join(", ", increase.From))));
                }
            }

            resolved.Add((replacement.Invalid, new ChoiceItem(option.Index, option.Name), raised));
        }

        foreach (var (invalid, selected, ability) in resolved)
        {
            if (invalid.ClassIndex is null)
            {
                if (selected is null)
                {
                    character.RemoveOriginChoices(k => k == invalid.Key);
                }
                else
                {
                    var current = character.OriginChoice(invalid.Key)?.Selection;
                    character.RecordOriginChoice(
                        invalid.Key,
                        new ChoiceSelection { Kind = OriginChoiceKeys.FeatKind, Name = current?.Name ?? Strings.CharDefaultFeatName, SetId = invalid.SetId, Feat = selected, Ability = ability },
                        now);
                }

                continue;
            }

            var level = character.Classes.FirstOrDefault(c => c.ClassIndex == invalid.ClassIndex)?.Level ?? invalid.Level;
            var selection = invalid.IsFeat
                ? new ChoiceSelection { Kind = nameof(LevelChoiceKind.AsiOrFeat), Name = string.Empty, SetId = invalid.SetId, Feat = selected, Ability = ability, Replaced = [invalid.Item] }
                : new ChoiceSelection { Kind = invalid.Kind, Name = string.Empty, SetId = invalid.SetId, Selected = selected is null ? [] : [selected], Replaced = [invalid.Item] };
            character.RecordChoice(Math.Max(1, level), invalid.ClassIndex, invalid.Key, selection, now);
        }

        var replaced = resolved.Select(r => r.Invalid.Item.Index).ToList();
        await ChoiceGrants.ApplyAsync(catalog, character, replaced, now, cancellationToken);
        return replaced;
    }

    private static (string? Index, string? Ability) Parse(PlannedReplacement replacement, JsonElement selected)
    {
        switch (selected.ValueKind)
        {
            case JsonValueKind.Undefined or JsonValueKind.Null:
                return (null, null);
            case JsonValueKind.Array when selected.GetArrayLength() == 0:
                return (null, null);
            case JsonValueKind.Array when selected.GetArrayLength() == 1 && selected[0].ValueKind == JsonValueKind.String:
                return (LevelUpPlanner.NormalizeIndex(selected[0].GetString() ?? string.Empty), null);
            case JsonValueKind.Object when replacement.Invalid.IsFeat:
                string? feat = null;
                string? ability = null;
                foreach (var property in selected.EnumerateObject())
                {
                    switch (property.Name.ToLowerInvariant())
                    {
                        case "feat" when property.Value.ValueKind == JsonValueKind.String:
                            feat = property.Value.GetString()?.Trim();
                            break;
                        case "ability" when property.Value.ValueKind is JsonValueKind.String or JsonValueKind.Null:
                            ability = property.Value.GetString()?.Trim().ToLowerInvariant();
                            break;
                        default:
                            throw AppException.Validation("choices", string.Format(Strings.CharChoiceUnknownFieldNamed, replacement.Choice.ShownName, property.Name));
                    }
                }

                return (string.IsNullOrEmpty(feat) ? null : feat, string.IsNullOrEmpty(ability) ? null : ability);
            default:
                throw AppException.Validation("choices", string.Format(Strings.CharInvalidSingleSelected, replacement.Choice.ShownName));
        }
    }
}
