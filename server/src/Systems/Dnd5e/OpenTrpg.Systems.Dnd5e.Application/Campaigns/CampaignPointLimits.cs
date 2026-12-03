using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Campaigns;

public sealed record CampaignPointLimits(int InspirationMax, int? DesperationMax)
{
    public static CampaignPointLimits Base { get; } = new(1, null);

    public bool StarterFeats { get; init; }

    public static CampaignPointLimits From(IReadOnlyList<OptionalRuleDefinition> available, Dnd5eCampaignRules? rules)
    {
        ArgumentNullException.ThrowIfNull(available);
        var limits = Base;
        foreach (var (definition, values) in OptionalRuleValues.Enabled(available, rules))
        {
            var max = values.GetValueOrDefault(OptionalRuleKinds.MaxParameter);
            limits = definition.Kind switch
            {
                OptionalRuleKinds.InspirationStack => limits with { InspirationMax = Math.Max(limits.InspirationMax, max) },
                OptionalRuleKinds.DesperationPoints => limits with { DesperationMax = Math.Max(limits.DesperationMax ?? 0, max) },
                OptionalRuleKinds.StarterFeats => limits with { StarterFeats = true },
                _ => limits,
            };
        }

        return limits;
    }
}

public static class OptionalRuleValues
{
    public static IEnumerable<(OptionalRuleDefinition Definition, IReadOnlyDictionary<string, int> Values)> Enabled(
        IReadOnlyList<OptionalRuleDefinition> available,
        Dnd5eCampaignRules? rules)
    {
        ArgumentNullException.ThrowIfNull(available);
        foreach (var enabled in rules?.OptionalRules ?? [])
        {
            if (available.FirstOrDefault(r => r.Index == enabled.Index) is { } definition)
            {
                yield return (definition, Resolve(definition, enabled.Values));
            }
        }
    }

    public static IReadOnlyDictionary<string, int> Resolve(OptionalRuleDefinition definition, IReadOnlyDictionary<string, int>? values)
    {
        ArgumentNullException.ThrowIfNull(definition);
        return definition.Parameters.ToDictionary(
            p => p.Index,
            p => values is not null && values.TryGetValue(p.Index, out var value) && value >= p.Min && value <= p.Max ? value : p.Default,
            StringComparer.Ordinal);
    }
}

public sealed class CampaignPointLimitsReader(ICampaignRulesRepository rules, ICatalogRepository catalog, CatalogScopeContext scope)
{
    public async Task<CampaignPointLimits> ForCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default)
    {
        await scope.UseCampaignAsync(campaignId, cancellationToken);
        return CampaignPointLimits.From(await catalog.ListOptionalRulesAsync(cancellationToken), await rules.GetAsync(campaignId, cancellationToken));
    }
}
