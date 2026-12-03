using System.Diagnostics;
using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Api.Tests;
using OpenTrpg.Core.Api.Tests.Items;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using Xunit.Abstractions;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class PrivateThirdPartyPackApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

public partial class PrivateThirdPartyPackTests(PrivateThirdPartyPackApiFactory factory, ITestOutputHelper output) : IClassFixture<PrivateThirdPartyPackApiFactory>
{
    [Fact]
    public async Task The_private_third_party_pack_creates_and_levels_every_new_class_and_race_to_20()
    {
        if (FindPack() is not { } path)
        {
            return;
        }

        var clock = Stopwatch.StartNew();
        var json = await File.ReadAllTextAsync(path);
        var pack = JsonNode.Parse(json)!.AsObject();
        var classes = pack["classes"]!.AsArray().Select(c => c!.AsObject()).Where(c => c["extends"] is null).ToList();
        var mainClasses = classes.Where(c => c["auxiliary"]?.GetValue<bool>() != true).Select(c => c["index"]!.GetValue<string>()).ToList();
        var auxiliary = classes.Where(c => c["auxiliary"]?.GetValue<bool>() == true).Select(c => c["index"]!.GetValue<string>()).ToList();
        var origins = pack["races"]!.AsArray()
            .Select(r => r!.AsObject())
            .SelectMany(r => (r["subraces"]?.AsArray() is { Count: > 0 } subraces
                ? subraces.Select(s => (Race: r["index"]!.GetValue<string>(), Subrace: (string?)s!["index"]!.GetValue<string>()))
                : [(Race: r["index"]!.GetValue<string>(), Subrace: (string?)null)]))
            .ToList();
        Assert.NotEmpty(mainClasses);

        var baseline = await factory.CreateCampaignScenarioAsync();
        var srdHero = await SrdFighterAsync(baseline);
        var beforeSame = await RawDetailAsync(baseline.Player, srdHero);
        var before = Normalized(beforeSame);

        var admin = await factory.CreateAdminClientAsync();
        var response = await admin.PostAsync(PacksUrl, new StringContent(json, Encoding.UTF8, "application/json"));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
        var result = (await response.Content.ReadFromJsonAsync<ContentPackImportResultDto>())!;
        var packId = pack["id"]!.GetValue<string>();
        Assert.Equal((packId, 1, "dnd5e"), (result.Id, result.FormatVersion, result.SystemId));
        Assert.Equal(classes.Count, result.Counts["classes"]);
        Assert.Equal(pack["races"]!.AsArray().Count(r => r?["extends"] is null), result.Counts["races"]);
        Assert.Equal(origins.Count(o => o.Subrace is not null), result.Counts["subraces"]);
        output.WriteLine($"Imported in {clock.Elapsed.TotalSeconds:F1} s");

        Assert.Equal(beforeSame.ToJsonString(), (await RawDetailAsync(baseline.Player, srdHero)).ToJsonString());
        var other = await factory.CreateCampaignScenarioAsync();
        Assert.Equal(before, Normalized(await RawDetailAsync(other.Player, await SrdFighterAsync(other))));

        var s = await factory.CreateCampaignScenarioAsync();
        await s.EnablePacksAsync(packId);
        var problems = new List<string>();
        var walked = 0;

        foreach (var classIndex in mainClasses)
        {
            var started = clock.Elapsed;
            var (classProblems, id) = await WalkAsync(s, $"class {classIndex}", "human", null, classIndex, []);
            problems.AddRange(classProblems);
            if (id is { } walkedId)
            {
                var answered = (await DetailAsync(s.Player, walkedId)).System().Choices.Select(c => c.Key).ToHashSet(StringComparer.Ordinal);
                var levelOne = classes.Single(c => c["index"]!.GetValue<string>() == classIndex)["levelChoices"]?.AsArray()
                    .Select(c => c!.AsObject())
                    .Where(c => c["level"]!.GetValue<int>() == 1 && c["kind"]!.GetValue<string>() != "Subclass")
                    .Select(c => c["key"]!.GetValue<string>())
                    .Where(k => !answered.Contains(k))
                    .ToList() ?? [];
                if (levelOne.Count > 0)
                {
                    problems.Add($"class {classIndex}: level 1 choices not answered at creation: {string.Join(", ", levelOne)}.");
                }
            }

            walked++;
            output.WriteLine($"{classIndex}: {(clock.Elapsed - started).TotalSeconds:F1} s");
        }

        foreach (var (race, subrace) in origins)
        {
            var started = clock.Elapsed;
            problems.AddRange((await WalkAsync(s, $"race {subrace ?? race}", race, subrace, "fighter", [])).Problems);
            walked++;
            output.WriteLine($"{subrace ?? race}: {(clock.Elapsed - started).TotalSeconds:F1} s");
        }

        problems.AddRange((await WalkAsync(s, "auxiliary levels", "human", null, "bard", auxiliary)).Problems);
        walked++;

        output.WriteLine($"{walked} characters in {clock.Elapsed.TotalSeconds:F1} s");
        foreach (var line in _notes.Select(n => $"Note: {n}").Concat(problems))
        {
            output.WriteLine(line);
        }

        Assert.True(problems.Count == 0, string.Join("\n", problems));
    }
}
