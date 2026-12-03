using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record SoundDto(string Index, string Name, string Format, int DurationMs, string Sha256, string Url, string Source)
{
    public const string RoutePrefix = "/api/v1/systems/dnd5e/catalog/sounds/";

    public string? Attribution { get; init; }

    public CatalogProvenance? Provenance { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public static SoundDto From(SoundDefinition s, ContentTexts texts)
    {
        var t = texts.For(s.Source, s.LocalizedJson);
        return new(s.Index, t.Text("name", s.Name), s.Format, s.DurationMs, s.Sha256, $"{RoutePrefix}{s.Index}", s.Source)
        {
            Attribution = s.Attribution,
            Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}

public sealed record EventSoundDto(string Event, string Sound, string Source);

public sealed record SoundFile(byte[] Data, string Sha256, string ContentType);

public sealed class ListSoundsHandler(ICatalogSoundRepository sounds, IContentTextSource texts)
{
    public async Task<IReadOnlyList<SoundDto>> HandleAsync(CancellationToken cancellationToken = default)
    {
        var resolved = await texts.GetAsync(cancellationToken);
        return (await sounds.ListSoundsAsync(cancellationToken)).Select(s => SoundDto.From(s, resolved)).ToList();
    }
}

public sealed class GetSoundFileHandler(ICatalogSoundRepository sounds)
{
    public async Task<SoundFile> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var sound = await sounds.GetSoundAsync(index, cancellationToken) ?? throw CatalogErrors.SoundNotFound();
        return new SoundFile(sound.Data, sound.Sha256, SoundDefinition.ContentType);
    }
}

public sealed class ListEventSoundsHandler(ICatalogSoundRepository sounds)
{
    public async Task<IReadOnlyList<EventSoundDto>> HandleAsync(CancellationToken cancellationToken = default) =>
        (await sounds.ListEventSoundsAsync(cancellationToken)).Select(e => new EventSoundDto(e.Event, e.SoundIndex, e.Source)).ToList();
}
