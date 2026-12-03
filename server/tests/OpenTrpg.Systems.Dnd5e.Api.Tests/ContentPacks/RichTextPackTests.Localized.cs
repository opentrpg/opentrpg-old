using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class RichTextPackTests
{
    private const string TranslatedPack = """
        { "formatVersion": 1, "id": "rt-loc", "name": "Rich text translated", "version": "1",
          "spells": [
            { "index": "rt-loc-flare", "name": "Bright Flare", "level": 0, "school": "evocation", "castingTime": "1 action",
              "range": "30 feet", "duration": "Instantaneous", "classes": ["wizard"], "description": ["A bright flare."],
              "localized": { "es": { "name": "Destello" } } },
            { "index": "rt-loc-beam", "name": "Sun Beam", "level": 1, "school": "evocation", "castingTime": "1 action",
              "range": "60 feet", "duration": "Instantaneous", "classes": ["wizard"], "description": ["Pairs with [[spell:rt-loc-flare]]."],
              "localized": { "es": { "name": "Rayo solar", "description": ["Combina con [[spell:rt-loc-flare]]."] } } }
          ] }
        """;

    private const string BadTranslationPack = """
        { "formatVersion": 1, "id": "rt-tr", "name": "Rich text bad translation", "version": "1", "requires": ["rt-base"],
          "feats": [ { "index": "rt-tr-calm", "name": "Calm Breath", "description": ["You breathe slowly.", "See [[spell:rt-base-ember]]."],
            "localized": { "es": { "name": "Respiración **calma**",
              "description": ["Respiras despacio.", "Mira [[spell:rt-other-mist]].", "# Título", "| A | B |", "| --- | --- |", "| 1 | 2 | 3 |"] } } } ] }
        """;

    [Fact]
    public async Task Translated_texts_get_the_same_check_as_their_original_at_the_translation_path()
    {
        var errors = await ErrorsAsync(BadTranslationPack);

        const string D = "feats[0].localized.es.description";
        Assert.Contains(
            $"{D}[1]: The link target spell:rt-other-mist is not in the SRD, this pack or the packs in requires; fix the index or add its pack to requires.",
            errors);
        Assert.Contains($"{D}[2]: Headings are not allowed; write it as a bold paragraph: **Title**.", errors);
        Assert.Contains($"{D}[5]: This table row has 3 cells but the header has 2; give every row 2 cells.", errors);
        Assert.Contains("feats[0].localized.es.name: Plain text only; remove the markup (**, __, [[ ]]).", errors);
        Assert.Equal(4, errors.Count(e => e.StartsWith("feats[0]", StringComparison.Ordinal)));
    }

    [Fact]
    public async Task Link_labels_follow_the_request_language_and_originals_keep_the_original_names()
    {
        var admin = await ImportedAsync();

        var spanish = await SpellAsync(admin, "es");
        var english = await SpellAsync(admin, null);

        Assert.Equal("Combina con [[spell:rt-loc-flare|Destello]].", spanish.GetProperty("description")[0].GetString());
        Assert.Equal("Pairs with [[spell:rt-loc-flare|Bright Flare]].", spanish.GetProperty("original").GetProperty("description")[0].GetString());
        Assert.Equal("Pairs with [[spell:rt-loc-flare|Bright Flare]].", english.GetProperty("description")[0].GetString());
        Assert.Equal(JsonValueKind.Null, english.GetProperty("original").ValueKind);
    }

    private static async Task<JsonElement> SpellAsync(HttpClient client, string? language)
    {
        using var request = new HttpRequestMessage(HttpMethod.Get, $"{CatalogUrl}/spells/rt-loc-beam");
        if (language is not null)
        {
            request.Headers.TryAddWithoutValidation("Accept-Language", language);
        }

        var response = await client.SendAsync(request);
        var body = await response.Content.ReadAsStringAsync();
        Assert.True(response.IsSuccessStatusCode, body);
        return JsonDocument.Parse(body).RootElement.Clone();
    }
}
