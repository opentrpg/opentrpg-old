namespace OpenTrpg.Core.Domain.Catalog;

public static class CatalogSources
{
    public const string Homebrew = "homebrew";

    public const int MaxLength = 60;

    public static bool IsReserved(string id) => id is Homebrew;
}
