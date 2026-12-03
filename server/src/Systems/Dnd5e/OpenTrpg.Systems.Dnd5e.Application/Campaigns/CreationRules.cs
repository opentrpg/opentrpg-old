using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Systems.Dnd5e.Application.Campaigns;

public sealed record AbilityScoreMethodDto(string Index, string Kind, string Name, IReadOnlyList<string> Description, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public int? Count { get; init; }

    public int? Sides { get; init; }

    public int? Drop { get; init; }

    public IReadOnlyList<int>? Values { get; init; }

    public int? Budget { get; init; }

    public int? Min { get; init; }

    public int? Max { get; init; }

    public IReadOnlyDictionary<int, int>? Costs { get; init; }

    public static AbilityScoreMethodDto From(AbilityScoreMethodDefinition m, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(m);
        var data = m.Data;
        var t = texts.For(m.Source, m.LocalizedJson);
        return new AbilityScoreMethodDto(m.Index, m.Kind, t.Text("name", m.Name), t.Paragraphs("description", m.Description), m.Source)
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
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record HitPointModeDto(string Index, string Kind, string Name, string Source)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public bool Allowed { get; init; } = true;

    public static HitPointModeDto From(HitPointModeDefinition m, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(m);
        var t = texts.For(m.Source, m.LocalizedJson);
        return new HitPointModeDto(m.Index, m.Kind, t.Text("name", m.Name), m.Source)
        {
            Provenance = CatalogProvenance.Parse(m.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed class ListAbilityScoreMethodsHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<AbilityScoreMethodDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListAbilityScoreMethodsAsync(cancellationToken)).Select(m => AbilityScoreMethodDto.From(m, resolved)).ToList();
    }
}

public sealed class ListHitPointModesHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<IReadOnlyList<HitPointModeDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return (await catalog.ListHitPointModesAsync(cancellationToken)).Select(m => HitPointModeDto.From(m, resolved)).ToList();
    }
}

public sealed class CreationRulesChecker(ICatalogRepository catalog, ICampaignRulesRepository rules, CatalogScopeContext scope, IContentTextSource texts)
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
            var resolved = await texts.GetAsync(cancellationToken);
            var shown = (await catalog.ListHitPointModesAsync(cancellationToken)).FirstOrDefault(m => m.Kind == kind) is { } declared
                ? resolved.Name(declared.Source, declared.LocalizedJson, declared.Name)
                : kind;
            throw AppException.Validation("hpMode", string.Format(Strings.CharHpModeNotAllowed, shown));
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
            throw AppException.Validation("baseAbilities", string.Format(Strings.CharAbilityMethodRejects, (await texts.GetAsync(cancellationToken)).Name(method.Source, method.LocalizedJson, method.Name)));
        }
    }
}
