using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

public sealed class StandalonePackValidator
{
    private readonly List<LoadedPack> _packs = [];

    private StandalonePackValidator()
    {
    }

    public static int FormatVersion => ContentPackValidator.CurrentFormatVersion;

    public static async Task<StandalonePackValidator> CreateAsync(CancellationToken cancellationToken = default)
    {
        PackJson pack;
        await using (var stream = SrdBasePack.Open())
        {
            pack = await Dnd5eCatalogSystem.DeserializeAsync(stream, cancellationToken);
        }

        var validator = BaseValidator();
        var rows = validator.Validate(pack);
        if (validator.Errors.Count > 0)
        {
            throw new InvalidOperationException($"The embedded SRD base pack is invalid: {validator.Errors[0]}");
        }

        var result = new StandalonePackValidator();
        result._packs.Add(new LoadedPack(Dnd5eCatalogSources.Srd, true, rows));
        return result;
    }

    public async Task<IReadOnlyList<string>> AddAsync(Stream json, CancellationToken cancellationToken = default)
    {
        PackJson pack;
        try
        {
            pack = await Dnd5eCatalogSystem.DeserializeAsync(json, cancellationToken);
        }
        catch (ContentPackInvalidException exception)
        {
            return exception.Errors;
        }

        if (pack.Id?.Trim() == Dnd5eCatalogSources.Srd)
        {
            var baseValidator = BaseValidator();
            baseValidator.Validate(pack);
            return baseValidator.Errors.Count > 0 ? Dnd5eCatalogSystem.Invalid(baseValidator.Errors).Errors : [];
        }

        var reach = new HashSet<string>(StringComparer.Ordinal) { Dnd5eCatalogSources.Srd };
        reach.UnionWith((pack.Requires ?? []).OfType<string>().Select(r => r.Trim()));
        reach.UnionWith(TranslationTargets.Sources(pack));
        var ownId = pack.Id?.Trim() ?? string.Empty;
        reach.Add(ownId);
        var others = _packs.Where(p => p.Id != ownId).ToList();
        var context = StandalonePackContext.Build(others, reach, ownId) with
        {
            ItemContents = SrdBasePack.ItemContents,
            Translations = StandaloneTranslationTargets.Build(others, pack),
        };
        var validator = new ContentPackValidator(context);
        var rows = validator.Validate(pack);
        if (validator.Id.Length > 0)
        {
            await ContentPackCollisions.CheckAsync(validator, (table, keys) => Task.FromResult(StandalonePackContext.Rows(others, table, keys)));
        }

        if (validator.Errors.Count > 0)
        {
            return Dnd5eCatalogSystem.Invalid(validator.Errors).Errors;
        }

        _packs.RemoveAll(p => p.Id == validator.Id);
        if (validator.Kind == Core.Domain.Catalog.ContentPackKind.Content)
        {
            _packs.Add(new LoadedPack(validator.Id, false, rows) { Language = validator.Language });
        }

        return [];
    }

    private static ContentPackValidator BaseValidator()
    {
        var reach = new HashSet<string>(StringComparer.Ordinal) { Dnd5eCatalogSources.Srd };
        return new ContentPackValidator(StandalonePackContext.Build([], reach, Dnd5eCatalogSources.Srd) with { BaseId = Dnd5eCatalogSources.Srd });
    }
}
