using System.Globalization;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private CatalogProvenance? _defaultProvenance;

    public string? Edition { get; private set; }

    public DateOnly? ReleasedOn { get; private set; }

    private void PackProvenance(PackJson pack)
    {
        Edition = SingleLineText("edition", pack.Edition, CatalogProvenance.EditionMaxLength);
        ReleasedOn = ReleaseDate("releasedOn", pack.ReleasedOn);
        _defaultProvenance = ProvenanceOf("defaultProvenance", pack.DefaultProvenance);
    }

    private string? Provenance(string path, PackProvenanceJson? value)
    {
        var own = ProvenanceOf($"{path}.provenance", value) ?? new CatalogProvenance(null, null, null);
        return CatalogProvenance.ToJson(own.Over(_defaultProvenance));
    }

    private CatalogProvenance? ProvenanceOf(string path, PackProvenanceJson? value) =>
        value is null
            ? null
            : new CatalogProvenance(
                SingleLineText($"{path}.book", value.Book, CatalogProvenance.BookMaxLength),
                SingleLineText($"{path}.edition", value.Edition, CatalogProvenance.EditionMaxLength),
                SingleLineText($"{path}.page", value.Page, CatalogProvenance.PageMaxLength));

    private string? SingleLineText(string path, string? value, int maxLength)
    {
        var text = NullableText(path, value, maxLength);
        if (text is not null && text.IndexOfAny(['\n', '\r']) >= 0)
        {
            AddError(path, Strings.PackSingleLine);
        }

        return text;
    }

    private DateOnly? ReleaseDate(string path, string? value)
    {
        var text = value?.Trim();
        if (string.IsNullOrEmpty(text))
        {
            return null;
        }

        if (DateOnly.TryParseExact(text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var date))
        {
            return date;
        }

        AddError(path, Strings.PackDateInvalid);
        return null;
    }
}
