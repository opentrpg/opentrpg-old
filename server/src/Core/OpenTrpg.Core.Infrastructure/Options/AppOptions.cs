namespace OpenTrpg.Core.Infrastructure.Options;

public sealed class AppOptions
{
    public const string SectionName = "App";

    public string PublicUrl { get; set; } = string.Empty;

    public string DefaultTimeZone { get; set; } = "Europe/Madrid";
}
