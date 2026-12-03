using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed class SoundDefinition
{
    public const string OpusFormat = "opus";

    public const string ContentType = "audio/ogg";

    public const int FormatMaxLength = 16;

    public const int Sha256Length = 64;

    public required string Index { get; init; }

    public required string Name { get; init; }

    public string LocalizedJson { get; init; } = LocalizedText.Empty;

    public string Format { get; init; } = OpusFormat;

    public int DurationMs { get; init; }

    public byte[] Data { get; init; } = [];

    public string Sha256 { get; init; } = string.Empty;

    public string? Attribution { get; init; }

    public string? ProvenanceJson { get; init; }

    public string Source { get; init; } = Dnd5eCatalogSources.Srd;
}

public sealed class EventSoundDefinition
{
    public const int EventMaxLength = 40;

    public static IReadOnlyList<string> Events { get; } =
        ["level-up", "rest", "message", "request", "approved", "rejected", "turn", "shop", "activation", "dice",
         "spend", "recover", "damage", "heal", "down", "concentration"];

    public required string Source { get; init; }

    public required string Event { get; init; }

    public required string SoundIndex { get; init; }
}

public static class SoundLimits
{
    public const int MaxBytes = 128 * 1024;

    public const int MaxTotalBytes = 2 * 1024 * 1024;

    public const int MaxSounds = 50;

    public const int MaxDurationMs = 5000;

    public const int DurationToleranceMs = 50;
}
