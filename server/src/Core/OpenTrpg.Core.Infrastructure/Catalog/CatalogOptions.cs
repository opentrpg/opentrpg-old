namespace OpenTrpg.Core.Infrastructure.Catalog;

public sealed class CatalogOptions
{
    public const string SectionName = "Catalog";

    public bool SeedOnStartup { get; set; } = true;
}
