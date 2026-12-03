using OpenTrpg.Core.Domain.Library;

namespace OpenTrpg.Core.Application.Abstractions.Persistence;

public sealed record RecommendedDocument(LibraryDocument Document, string? Note);

public interface ILibraryRepository
{
    Task<IReadOnlyList<LibraryDocument>> ListAsync(string? search, LibraryCategory? category, CancellationToken cancellationToken = default);

    Task<LibraryDocument?> GetAsync(Guid id, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<RecommendedDocument>> ListRecommendedAsync(Guid campaignId, CancellationToken cancellationToken = default);

    Task<CampaignDocument?> GetRecommendationAsync(Guid campaignId, Guid documentId, CancellationToken cancellationToken = default);

    void Add(LibraryDocument document);

    void Remove(LibraryDocument document);

    void Add(CampaignDocument recommendation);

    void Remove(CampaignDocument recommendation);
}
