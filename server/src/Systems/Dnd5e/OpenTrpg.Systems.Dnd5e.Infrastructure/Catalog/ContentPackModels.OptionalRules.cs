namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackOptionalRuleJson
{
    public string? Index { get; set; }

    public string? Kind { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public List<PackOptionalRuleParameterJson?>? Parameters { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackOptionalRuleParameterJson
{
    public string? Index { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public int? Min { get; set; }

    public int? Max { get; set; }

    public int? Default { get; set; }
}

internal sealed class PackAbilityScoreMethodJson
{
    public string? Index { get; set; }

    public string? Kind { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNamedTextsJson?>? Localized { get; set; }

    public List<string?>? Description { get; set; }

    public string? Dice { get; set; }

    public int? Drop { get; set; }

    public List<int?>? Values { get; set; }

    public int? Budget { get; set; }

    public int? Min { get; set; }

    public int? Max { get; set; }

    public Dictionary<string, int?>? Costs { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackHitPointModeJson
{
    public string? Index { get; set; }

    public string? Kind { get; set; }

    public string? Name { get; set; }

    public Dictionary<string, PackNameTextsJson?>? Localized { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}

internal sealed class PackNpcNamesJson
{
    public string? Index { get; set; }

    public List<string?>? Races { get; set; }

    public List<string?>? Starts { get; set; }

    public List<string?>? Middles { get; set; }

    public List<string?>? Ends { get; set; }

    public List<string?>? Families { get; set; }

    public PackProvenanceJson? Provenance { get; set; }
}
