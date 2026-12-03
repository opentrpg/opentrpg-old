using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public static class Dnd5eCatalogSources
{
    public const string SystemId = "dnd5e";

    public const string Srd = "srd";

    public const string SrdName = "SRD 5.1";

    public const string Extras = "opentrpg-extras";

    public static bool IsReserved(string id) => id is Srd or Extras || CatalogSources.IsReserved(id);
}
