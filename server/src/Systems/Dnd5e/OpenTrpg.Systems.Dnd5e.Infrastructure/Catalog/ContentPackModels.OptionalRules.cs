namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackOptionalRuleJson
{
    public string? Index { get; set; }

    public string? Kind { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, string?>? LocalizedNames { get; set; }

    public List<string?>? Description { get; set; }

    public List<PackOptionalRuleParameterJson?>? Parameters { get; set; }
}

internal sealed class PackOptionalRuleParameterJson
{
    public string? Index { get; set; }

    public int? Min { get; set; }

    public int? Max { get; set; }

    public int? Default { get; set; }
}
