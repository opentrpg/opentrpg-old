using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;

namespace OpenTrpg.Core.Application.ContentPacks;

public interface IContentTextSource
{
    Task<ContentTexts> GetAsync(CancellationToken cancellationToken = default);
}

public sealed class ContentTextSource(IContentPackRepository packs, IContentLanguages languages) : IContentTextSource
{
    private ContentTexts? _texts;

    public async Task<ContentTexts> GetAsync(CancellationToken cancellationToken = default)
    {
        if (_texts is null)
        {
            var sources = await packs.ListLanguagesAsync(cancellationToken);
            _texts = new ContentTexts(languages.Current, sources);
        }

        return _texts;
    }
}
