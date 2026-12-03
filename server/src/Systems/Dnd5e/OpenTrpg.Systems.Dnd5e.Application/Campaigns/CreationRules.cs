using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Campaigns;

public sealed record AbilityScoreMethodDto(string Index, string Kind, string Name, IReadOnlyDictionary<string, string>? LocalizedNames, IReadOnlyList<string> Description, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public int? Count { get; init; }

    public int? Sides { get; init; }

    public int? Drop { get; init; }

    public IReadOnlyList<int>? Values { get; init; }

    public int? Budget { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public IReadOnlyDictionary<int, int>? Costs { get; init; }

    public static AbilityScoreMethodDto From(AbilityScoreMethodDefinition m)
    {
        ArgumentNullException.ThrowIfNull(m);
        var data = m.Data;
        return new AbilityScoreMethodDto(m.Index, m.Kind, m.Name, CatalogLocalizedNames.Parse(m.LocalizedNamesJson), m.Description, m.Source)
        {
            Count = data.Count,
            Sides = data.Sides,
            Drop = data.Drop,
            Values = data.Values,
            Budget = data.Budget,
            Min = data.Min,
            Max = data.Max,
            Costs = data.Costs,
            Provenance = CatalogProvenance.Parse(m.ProvenanceJson),
        };
    }
}

public sealed record HitPointModeDto(string Index, string Kind, string Name, IReadOnlyDictionary<string, string>? LocalizedNames, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public bool Allowed { get; init; } = true;

    public static HitPointModeDto From(HitPointModeDefinition m)
    {
        ArgumentNullException.ThrowIfNull(m);
        return new HitPointModeDto(m.Index, m.Kind, m.Name, CatalogLocalizedNames.Parse(m.LocalizedNamesJson), m.Source)
        {
            Provenance = CatalogProvenance.Parse(m.ProvenanceJson),
        };
    }
}

public sealed class ListAbilityScoreMethodsHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<AbilityScoreMethodDto>> HandleAsync(CancellationToken cancellationToken = default) =>
        (await catalog.ListAbilityScoreMethodsAsync(cancellationToken)).Select(AbilityScoreMethodDto.From).ToList();
}

public sealed class ListHitPointModesHandler(ICatalogRepository catalog)
{
    public async Task<IReadOnlyList<HitPointModeDto>> HandleAsync(CancellationToken cancellationToken = default) =>
        (await catalog.ListHitPointModesAsync(cancellationToken)).Select(HitPointModeDto.From).ToList();
}

public sealed class CreationRulesChecker(ICatalogRepository catalog, ICampaignRulesRepository rules, CatalogScopeContext scope)
{
    public async Task<IReadOnlyList<string>> AllowedHitPointModesAsync(Guid campaignId, CancellationToken cancellationToken = default)
    {
        await scope.UseCampaignAsync(campaignId, cancellationToken);
        var declared = (await catalog.ListHitPointModesAsync(cancellationToken)).Select(m => m.Kind).Distinct(StringComparer.Ordinal).ToList();
        var chosen = (await rules.GetAsync(campaignId, cancellationToken))?.HitPointModes;
        return chosen is null ? declared : declared.Where(chosen.Contains).ToList();
    }

    public async Task EnsureHitPointModeAsync(Guid campaignId, HpMode mode, CancellationToken cancellationToken = default)
    {
        var kind = HitPointModeKinds.Of(mode);
        if (!(await AllowedHitPointModesAsync(campaignId, cancellationToken)).Contains(kind))
        {
            throw AppException.Validation("hpMode", string.Format(Strings.CharHpModeNotAllowed, kind));
        }
    }

    public async Task EnsurePatchAsync(Dnd5eCharacter character, SheetPatch patch, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(character);
        ArgumentNullException.ThrowIfNull(patch);
        if (patch.HpMode is not null)
        {
            await EnsureHitPointModeAsync(character.CampaignId, EnumNames.Parse<HpMode>(patch.HpMode), cancellationToken);
        }

        if (patch.AbilityScoreMethod is not { } index)
        {
            return;
        }

        if (patch.BaseAbilities is not { } scores)
        {
            throw AppException.Validation("baseAbilities", Strings.CharAbilityMethodNeedsScores);
        }

        await scope.UseCampaignAsync(character.CampaignId, cancellationToken);
        var method = (await catalog.ListAbilityScoreMethodsAsync(cancellationToken)).FirstOrDefault(m => m.Index == index)
            ?? throw AppException.Validation("abilityScoreMethod", string.Format(Strings.CharAbilityMethodUnknown, index));
        if (!AbilityScoreMethodKinds.Accepts(method.Kind, method.Data, [scores.Str, scores.Dex, scores.Con, scores.Int, scores.Wis, scores.Cha]))
        {
            throw AppException.Validation("baseAbilities", string.Format(Strings.CharAbilityMethodRejects, method.Name));
        }
    }
}
