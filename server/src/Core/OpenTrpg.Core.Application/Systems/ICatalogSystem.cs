namespace OpenTrpg.Core.Application.Systems;

public interface ICatalogSystem
{
    IReadOnlyList<string> DefinitionTypes { get; }

    bool IsReservedSource(string id);

    Task LoadBasePackAsync(CancellationToken cancellationToken = default);

    Task<PackChangePlan> PlanPackAsync(Stream json, CancellationToken cancellationToken = default);

    Task<PackImportResult> ImportPackAsync(Stream json, CancellationToken cancellationToken = default);

    Task DeletePackAsync(string packId, CancellationToken cancellationToken = default);
}

public sealed record PackImportResult(string Id, string Name, string Version, IReadOnlyDictionary<string, int> Counts)
{
    public int FormatVersion { get; init; }

    public string? Edition { get; init; }

    public DateOnly? ReleasedOn { get; init; }

    public IReadOnlyList<string> Requires { get; init; } = [];

    public string ElementsJson { get; init; } = "{}";

    public string Language { get; init; } = Domain.Catalog.LocalizedText.DefaultLanguage;

    public string LocalizedJson { get; init; } = Domain.Catalog.LocalizedText.Empty;

    public Domain.Catalog.ContentPackKind Kind { get; init; } = Domain.Catalog.ContentPackKind.Content;
}
