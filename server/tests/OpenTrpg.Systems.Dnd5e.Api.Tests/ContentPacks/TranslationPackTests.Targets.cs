using System.Net;
using System.Text.Json;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class TranslationPackTests
{
    private static readonly SemaphoreSlim TargetsLock = new(1, 1);

    [Theory]
    [InlineData("features", "tenet-ink", "Ink Sense")]
    [InlineData("reference", "tenet-script", "Old Script")]
    [InlineData("optionSets", "tenet-seals", "Seals")]
    public async Task The_reimport_preview_lists_translations_of_features_reference_entries_and_option_sets_left_without_target(string type, string index, string name)
    {
        await TargetsLock.WaitAsync();
        try
        {
            var admin = await ImportedAsync();
            if (!(await admin.GetStringAsync(PacksUrl)).Contains("\"tenet-es\"", StringComparison.Ordinal))
            {
                await ImportAsync(admin, TranslationTargetPacks.Content());
                await ImportAsync(admin, TranslationTargetPacks.Translation());
            }

            var preview = await admin.PostAsync($"{PacksUrl}?dryRun=true", Json(TranslationTargetPacks.Without(type)));
            Assert.Equal(HttpStatusCode.OK, preview.StatusCode);
            var missing = JsonDocument.Parse(await preview.Content.ReadAsStringAsync()).RootElement.GetProperty("translationsWithoutTarget")
                .EnumerateArray().Select(m => (Text(m, "type"), Text(m, "index"), Text(m, "name"))).ToList();
            Assert.Equal([(type, index, name)], missing);
        }
        finally
        {
            TargetsLock.Release();
        }
    }
}
