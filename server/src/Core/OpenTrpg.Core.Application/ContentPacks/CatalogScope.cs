using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.ContentPacks;

public sealed record CatalogScope(Guid? CampaignId, IReadOnlySet<string> Sources)
{
    public bool IsGlobal => CampaignId is null;

    public bool Allows(string source) => Sources.Contains(source);

    public static CatalogScope ForCampaign(Guid campaignId, IEnumerable<string> baseSources, IEnumerable<string> enabledPacks) =>
        new(campaignId, baseSources.Concat(enabledPacks).Append(CatalogSources.Homebrew).ToHashSet(StringComparer.Ordinal));
}

public interface ICatalogScopeResolver
{
    Task<CatalogScope> ForCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<CatalogScope> ForCharacterAsync(Guid characterId, CancellationToken cancellationToken = default);

    Task<CatalogScope> GlobalAsync(CancellationToken cancellationToken = default);
}

public sealed class CatalogScopeContext(ICatalogScopeResolver resolver)
{
    public CatalogScope? Current { get; private set; }

    public void Use(CatalogScope scope) => Current = scope;

    public async Task<CatalogScope> UseCampaignAsync(Guid campaignId, CancellationToken cancellationToken = default)
    {
        if (Current is { CampaignId: { } current } scope && current == campaignId)
        {
            return scope;
        }

        Current = await resolver.ForCampaignAsync(campaignId, cancellationToken);
        return Current;
    }

    public bool Allows(string source) => Current?.Allows(source) ?? true;
}
