namespace OpenTrpg.Core.Domain.Catalog;

public sealed record ResolvedName(string Name, string? OriginalName)
{
    public static ResolvedName Of(string name, string original) => new(name, name == original ? null : original);
}
