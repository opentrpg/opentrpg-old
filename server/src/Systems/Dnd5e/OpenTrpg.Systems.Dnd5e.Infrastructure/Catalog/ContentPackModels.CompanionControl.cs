namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed class PackCompanionCommandJson
{
    public string? Cost { get; set; }

    public bool? OncePerTurn { get; set; }
}

internal sealed class PackCompanionSharedJson
{
    public string? Key { get; set; }

    public string? Label { get; set; }

    public Dictionary<string, PackShortLabelTextsJson?>? Localized { get; set; }

    public int? Count { get; set; }
}

internal sealed class PackCompanionWithoutOrdersJson
{
    public List<string?>? When { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackRichTextTextsJson?>? Localized { get; set; }
}

internal sealed class PackCompanionSpellChannelJson
{
    public bool? ExcludeTouch { get; set; }

    public string? Text { get; set; }

    public Dictionary<string, PackRichTextTextsJson?>? Localized { get; set; }
}
