using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

public sealed class SrdOnlyApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public sealed class SrdPackEquivalenceTests(SrdOnlyApiFactory factory) : IClassFixture<SrdOnlyApiFactory>
{
    private const string FixtureName = "srd-before-34c.json";

    [Fact]
    public async Task The_srd_catalog_matches_the_capture_taken_before_the_pack()
    {
        factory.CreateClient().Dispose();
        JsonObject actual = null!;
        await factory.WithDbAsync(db =>
        {
            actual = SrdSnapshot.Capture(db);
            return Task.CompletedTask;
        });

        var fixturePath = Path.GetFullPath(Path.Combine(SourceDirectory(), "Fixtures", FixtureName));
        if (Environment.GetEnvironmentVariable("UPDATE_API_FIXTURES") == "1" || !File.Exists(fixturePath))
        {
            await File.WriteAllTextAsync(fixturePath, actual.ToJsonString(SrdSnapshot.Indented) + "\n");
            return;
        }

        var expected = JsonNode.Parse(await File.ReadAllTextAsync(fixturePath))!.AsObject();
        var differences = SrdSnapshot.Compare(expected, actual);
        if (differences.Count > 0)
        {
            var actualPath = Path.ChangeExtension(fixturePath, ".actual.json");
            await File.WriteAllTextAsync(actualPath, actual.ToJsonString(SrdSnapshot.Indented) + "\n");
            Assert.Fail($"The SRD catalog differs from {FixtureName} ({differences.Count} differences; actual written to {actualPath}):\n"
                + string.Join("\n", differences.Take(60)));
        }
    }

    private static string SourceDirectory([CallerFilePath] string path = "") => Path.GetDirectoryName(path)!;
}
