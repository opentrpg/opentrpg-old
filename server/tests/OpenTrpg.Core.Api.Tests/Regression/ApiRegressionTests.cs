using System.Net.Http.Json;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using OpenTrpg.Core.Domain.Characters;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using OpenTrpg.Core.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Rules;

namespace OpenTrpg.Core.Api.Tests.Regression;

public sealed class ApiRegressionTests(RegressionApiFactory factory) : IClassFixture<RegressionApiFactory>
{
    private const string FixtureName = "api-regression.json";

    [Fact]
    public async Task Every_route_answers_as_the_fixture_records()
    {
        var run = new RegressionRun(factory);
        await run.ExecuteAsync();
        var actual = run.Render();

        var fixturePath = Path.GetFullPath(Path.Combine(SourceDirectory(), "..", "Fixtures", FixtureName));
        if (Environment.GetEnvironmentVariable("UPDATE_API_FIXTURES") == "1" || !File.Exists(fixturePath))
        {
            await File.WriteAllTextAsync(fixturePath, actual);
            return;
        }

        var expected = await File.ReadAllTextAsync(fixturePath);
        if (Canonical(expected) != Canonical(actual))
        {
            var actualPath = Path.ChangeExtension(fixturePath, ".actual.json");
            await File.WriteAllTextAsync(actualPath, actual);
            Assert.Fail($"The API answers differ from {FixtureName} (first difference at step '{FirstDifference(expected, actual)}'); actual written to {actualPath}.");
        }
    }

    private static string Canonical(string json) => Sorted(JsonNode.Parse(json))?.ToJsonString() ?? "null";

    private static JsonNode? Sorted(JsonNode? node) => node switch
    {
        JsonObject o => new JsonObject(o.OrderBy(p => p.Key, StringComparer.Ordinal)
            .Select(p => KeyValuePair.Create(p.Key, Sorted(p.Value)))),
        JsonArray a => new JsonArray(a.Select(Sorted).ToArray()),
        null => null,
        _ => node.DeepClone(),
    };

    private static string SourceDirectory([CallerFilePath] string path = "") => Path.GetDirectoryName(path)!;

    private static string FirstDifference(string expected, string actual)
    {
        var expectedSteps = JsonNode.Parse(expected)!.AsArray();
        var actualSteps = JsonNode.Parse(actual)!.AsArray();
        for (var i = 0; i < Math.Max(expectedSteps.Count, actualSteps.Count); i++)
        {
            var e = i < expectedSteps.Count ? Sorted(expectedSteps[i])?.ToJsonString() : null;
            var a = i < actualSteps.Count ? Sorted(actualSteps[i])?.ToJsonString() : null;
            if (e != a)
            {
                return ((i < actualSteps.Count ? actualSteps[i] : expectedSteps[i])!["step"]!).GetValue<string>();
            }
        }

        return "?";
    }
}
