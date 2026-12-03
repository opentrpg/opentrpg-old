using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class OriginChoicesHandler
{
    private static ChoiceSelection ResolveFeat(PlannedOriginChoice choice, JsonElement selected)
    {
        string? featIndex = null;
        string? ability = null;
        List<string>? removed = null;
        if (selected.ValueKind == JsonValueKind.Array && selected.GetArrayLength() == 1 && selected[0].ValueKind == JsonValueKind.String)
        {
            featIndex = selected[0].GetString()?.Trim();
        }
        else if (selected.ValueKind == JsonValueKind.Object)
        {
            foreach (var property in selected.EnumerateObject())
            {
                switch (property.Name.ToLowerInvariant())
                {
                    case "feat" when property.Value.ValueKind == JsonValueKind.String:
                        featIndex = property.Value.GetString()?.Trim();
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
                        throw AppException.Validation("choices", string.Format(Strings.CharChoiceUnknownFieldNamed, choice.Name, property.Name));
                }
            }
        }

        if (string.IsNullOrEmpty(featIndex))
        {
            throw AppException.Validation("choices", string.Format(Strings.CharOriginFeatShape, choice.Name));
        }

        var feat = choice.Option(featIndex) ?? throw AppException.Validation("choices", string.Format(Strings.CharFeatUnavailable, featIndex));
        if (!feat.Eligible)
        {
            throw AppException.Validation("choices", string.Format(Strings.CharOptionRequirementsNotMet, feat.Name, feat.Reason));
        }

        string? raised = null;
        if (feat.Definition?.AbilityIncrease is { } increase)
        {
            raised = string.IsNullOrEmpty(ability) ? (increase.From.Count == 1 ? increase.From[0] : null) : ability;
            if (raised is null || !Abilities.IsValid(raised) || (increase.From.Count > 0 && !increase.From.Contains(raised, StringComparer.Ordinal)))
            {
                throw AppException.Validation("choices", string.Format(Strings.CharFeatPickAbility, feat.Name, (increase.From.Count == 0 ? Strings.CharWordAny : string.Join(", ", increase.From))));
            }
        }
        else if (!string.IsNullOrEmpty(ability))
        {
            throw AppException.Validation("choices", string.Format(Strings.CharFeatNoAbility, feat.Name));
        }

        return new ChoiceSelection
        {
            Kind = choice.Kind,
            Name = choice.Name,
            SetId = feat.Definition?.SetId ?? OptionSets.Feats,
            Feat = new ChoiceItem(feat.Index, feat.Name),
            Ability = raised,
            RemovedSavingThrows = RemovedSavingThrowsOf(feat, removed),
        };
    }

    internal static List<string>? RemovedSavingThrowsOf(PlannedOption feat, List<string>? removed)
    {
        var rule = feat.Definition?.Grants.RemoveSavingThrows;
        if (rule is null || rule.Fixed.Count > 0)
        {
            if (removed is { Count: > 0 })
            {
                throw AppException.Validation("choices", string.Format(Strings.CharOriginNoSavesToLose, feat.Name));
            }

            return null;
        }

        var chosen = (removed ?? []).Distinct(StringComparer.Ordinal).ToList();
        if (chosen.Count != rule.Choose
            || chosen.Any(a => !Abilities.IsValid(a) || (rule.From.Count > 0 && !rule.From.Contains(a, StringComparer.Ordinal))))
        {
            var from = rule.From.Count == 0 ? Strings.CharWordAny : string.Join(", ", rule.From);
            throw AppException.Validation("choices", string.Format(Strings.CharOriginSavesToLose, feat.Name, rule.Choose, from));
        }

        return chosen;
    }
}
