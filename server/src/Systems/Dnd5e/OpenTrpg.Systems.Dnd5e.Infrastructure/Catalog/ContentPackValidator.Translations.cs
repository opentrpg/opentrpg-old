using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private static readonly HashSet<string> TranslationFields = new(StringComparer.Ordinal)
    {
        nameof(PackJson.Schema), nameof(PackJson.FormatVersion), nameof(PackJson.System), nameof(PackJson.Id), nameof(PackJson.Name),
        nameof(PackJson.Language), nameof(PackJson.Kind), nameof(PackJson.Translates), nameof(PackJson.Translations), nameof(PackJson.Version),
        nameof(PackJson.Attribution), nameof(PackJson.Edition), nameof(PackJson.ReleasedOn),
    };

    public ContentPackKind Kind { get; private set; } = ContentPackKind.Content;

    public IReadOnlyList<CatalogTranslation> Translations { get; private set; } = [];

    public Dictionary<string, int> TranslatedCounts { get; } = new(StringComparer.Ordinal);

    private bool PackKind(PackJson pack)
    {
        var kind = pack.Kind?.Trim();
        if (kind == nameof(ContentPackKind.Translation))
        {
            Kind = ContentPackKind.Translation;
            return true;
        }

        if (kind is not null && kind != nameof(ContentPackKind.Content))
        {
            AddError("kind", Strings.PackKindInvalid);
        }

        if (pack.Translates is not null)
        {
            AddError("translates", Strings.PackTranslationOnly);
        }

        if (pack.Translations is not null)
        {
            AddError("translations", Strings.PackTranslationOnly);
        }

        return false;
    }

    private void Translation(PackJson pack)
    {
        if (pack.Language is null)
        {
            AddError("language", Strings.PackRequiredField);
        }

        foreach (var property in typeof(PackJson).GetProperties().Where(p => !TranslationFields.Contains(p.Name) && p.GetValue(pack) is not null))
        {
            AddError(JsonNamingPolicy.CamelCase.ConvertName(property.Name), Strings.PackTranslationContent);
        }

        var targets = _context.Translations ?? TranslationTargets.Empty;
        var translates = new List<string>();
        if (pack.Translates is not { Count: > 0 })
        {
            AddError("translates", Strings.PackRequiredField);
        }

        ForEachText("translates", pack.Translates, (path, value) =>
        {
            if (value == _id)
            {
                AddError(path, Strings.PackRequiresSelf);
            }
            else if (!targets.PackLanguages.TryGetValue(value, out var language))
            {
                AddError(path, string.Format(Strings.PackRequiredNotImported, value));
            }
            else if (language == Language)
            {
                AddError(path, string.Format(Strings.PackTranslationSameLanguage, value));
            }
            else if (!translates.Contains(value))
            {
                translates.Add(value);
            }
        });
        Requires = translates;
        if (pack.Translations is not { Count: > 0 })
        {
            AddError("translations", Strings.PackRequiredField);
            return;
        }

        var rows = new List<CatalogTranslation>();
        foreach (var (typeName, entries) in pack.Translations)
        {
            var path = $"translations.{typeName}";
            if (TranslationTypes.Find(typeName) is not { } type)
            {
                AddError(path, string.Format(Strings.PackTranslationUnknownType, TranslationTypes.Names));
                continue;
            }

            foreach (var (index, entry) in entries ?? [])
            {
                var entryPath = $"{path}.{index}";
                if (!targets.Elements.TryGetValue((type.Name, index), out var target) || !translates.Contains(target.Source))
                {
                    AddError(entryPath, string.Format(Strings.PackTranslationUnknownElement, index));
                    continue;
                }

                var patch = TranslationNode(entryPath, type.Model, entry ?? [], new TranslatedEntity(target.Entity), null);
                rows.Add(new CatalogTranslation
                {
                    Source = _id,
                    Language = Language,
                    TargetSource = target.Source,
                    ElementType = type.Name,
                    ElementIndex = index,
                    Json = patch.ToJsonString(),
                });
                TranslatedCounts[type.Name] = TranslatedCounts.GetValueOrDefault(type.Name) + 1;
            }
        }

        Translations = rows;
        CheckTextLinkReferences(new ContentPackRows());
    }
}
