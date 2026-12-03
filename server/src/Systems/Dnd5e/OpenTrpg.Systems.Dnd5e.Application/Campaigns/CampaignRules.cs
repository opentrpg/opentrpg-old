using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Campaigns;

public sealed record CampaignRulesDto
{
    public IReadOnlyList<OptionalRuleDto> OptionalRules { get; init; } = [];

    public IReadOnlyList<HitPointModeDto> HitPointModes { get; init; } = [];
}

public sealed record OptionalRuleDto(
    string Index,
    string Kind,
    string Name,
    IReadOnlyList<string> Description,
    string Source,
    IReadOnlyList<OptionalRuleParameterDto> Parameters,
    bool Enabled,
    IReadOnlyDictionary<string, int> Values)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}

public sealed record OptionalRuleParameterDto(string Index, string Name, int Min, int Max, int Default)
{
    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static OptionalRuleParameterDto From(OptionalRuleParameter p, string source, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(p);
        var t = texts.For(source, p.Localized?.ToJsonString());
        return new OptionalRuleParameterDto(p.Index, t.Text("name", p.Name), p.Min, p.Max, p.Default) { Language = t.Language, Original = t.Original };
    }
}

public sealed record OptionalRuleSwitch(string Index, bool Enabled, IReadOnlyDictionary<string, int>? Values);

public sealed record UpdateCampaignRulesRequest(IReadOnlyList<OptionalRuleSwitch>? OptionalRules = null, IReadOnlyList<string>? HitPointModes = null);

public sealed class CampaignRulesHandler(
    ICampaignAccess access,
    ICampaignRulesRepository rules,
    ICatalogRepository catalog,
    CatalogScopeContext scope,
    IContentTextSource texts,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<CampaignRulesDto> GetAsync(Guid currentUserId, Guid campaignId, CancellationToken cancellationToken = default)
    {
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.Player, cancellationToken);
        return await ToDtoAsync(campaignId, await rules.GetAsync(campaignId, cancellationToken), cancellationToken);
    }

    public async Task<CampaignRulesDto> UpdateAsync(Guid currentUserId, Guid campaignId, UpdateCampaignRulesRequest request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        await access.RequireAsync(campaignId, currentUserId, CampaignRole.DM, cancellationToken);
        var now = clock.UtcNow;
        var current = await rules.GetAsync(campaignId, cancellationToken);
        if (current is null)
        {
            current = Dnd5eCampaignRules.Create(campaignId, now);
            rules.Add(current);
        }

        var changed = false;
        if (request.HitPointModes is { } modes)
        {
            await scope.UseCampaignAsync(campaignId, cancellationToken);
            var declared = (await catalog.ListHitPointModesAsync(cancellationToken)).Select(m => m.Kind).ToHashSet(StringComparer.Ordinal);
            if (modes.Count == 0 || modes.Any(m => !declared.Contains(m)))
            {
                throw AppException.Validation("hitPointModes", string.Format(Strings.CampaignHitPointModesInvalid, string.Join(", ", declared.Order(StringComparer.Ordinal))));
            }

            changed |= current.SetHitPointModes(modes, now);
        }

        if (request.OptionalRules is { } switches)
        {
            changed |= current.SetOptionalRules(await OptionalRulesAsync(campaignId, current, switches, cancellationToken), now);
        }

        await unitOfWork.SaveChangesAsync(cancellationToken);
        if (changed)
        {
            await notifier.NotifyAsync(new CampaignEvent(CampaignEventTypes.CampaignUpdated, campaignId, null, null, now), cancellationToken);
        }

        return await ToDtoAsync(campaignId, current, cancellationToken);
    }

    private async Task<CampaignRulesDto> ToDtoAsync(Guid campaignId, Dnd5eCampaignRules? current, CancellationToken cancellationToken)
    {
        await scope.UseCampaignAsync(campaignId, cancellationToken);
        var allowedModes = current?.HitPointModes;
        var resolved = await texts.GetAsync(cancellationToken);
        var modes = (await catalog.ListHitPointModesAsync(cancellationToken))
            .Select(m => HitPointModeDto.From(m, resolved) with { Allowed = allowedModes is null || allowedModes.Contains(m.Kind) })
            .ToList();
        var available = await catalog.ListOptionalRulesAsync(cancellationToken);
        var enabled = OptionalRuleValues.Enabled(available, current).ToDictionary(e => e.Definition.Index, e => e.Values, StringComparer.Ordinal);
        return new CampaignRulesDto
        {
            OptionalRules = available.Select(r => OptionalRule(r, resolved, enabled)).ToList(),
            HitPointModes = modes,
        };
    }

    private static OptionalRuleDto OptionalRule(OptionalRuleDefinition r, ContentTexts resolved, IReadOnlyDictionary<string, IReadOnlyDictionary<string, int>> enabled)
    {
        var t = resolved.For(r.Source, r.LocalizedJson);
        return new OptionalRuleDto(
            r.Index,
            r.Kind,
            t.Text("name", r.Name),
            t.Paragraphs("description", r.Description),
            r.Source,
            r.Parameters.Select(p => OptionalRuleParameterDto.From(p, r.Source, resolved)).ToList(),
            enabled.ContainsKey(r.Index),
            enabled.GetValueOrDefault(r.Index) ?? OptionalRuleValues.Resolve(r, null))
        {
            Provenance = CatalogProvenance.Parse(r.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    private async Task<List<EnabledOptionalRule>> OptionalRulesAsync(
        Guid campaignId,
        Dnd5eCampaignRules current,
        IReadOnlyList<OptionalRuleSwitch> switches,
        CancellationToken cancellationToken)
    {
        await scope.UseCampaignAsync(campaignId, cancellationToken);
        var available = await catalog.ListOptionalRulesAsync(cancellationToken);
        var result = current.OptionalRules.Where(r => available.Any(a => a.Index == r.Index)).ToDictionary(r => r.Index, StringComparer.Ordinal);
        foreach (var change in switches)
        {
            var definition = available.FirstOrDefault(r => r.Index == change.Index)
                ?? throw AppException.Validation("optionalRules", string.Format(Strings.CampaignOptionalRuleUnknown, change.Index));
            if (!change.Enabled)
            {
                result.Remove(change.Index);
                continue;
            }

            foreach (var (key, value) in change.Values ?? new Dictionary<string, int>())
            {
                if (definition.Parameters.FirstOrDefault(p => p.Index == key) is not { } parameter || value < parameter.Min || value > parameter.Max)
                {
                    throw AppException.Validation($"optionalRules.{change.Index}.{key}", string.Format(Strings.CampaignOptionalRuleValueInvalid, key, change.Index));
                }
            }

            result[change.Index] = new EnabledOptionalRule(change.Index, OptionalRuleValues.Resolve(definition, change.Values));
        }

        return result.Values.OrderBy(r => r.Index, StringComparer.Ordinal).ToList();
    }
}
