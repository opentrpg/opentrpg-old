using System.Net;
using System.Net.Http.Json;
using System.Text;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task<ContentPackImportResultDto> ImportAsync(HttpClient admin, string path)
    {
        var response = await admin.PostAsync(PacksUrl, new StringContent(await File.ReadAllTextAsync(path), Encoding.UTF8, "application/json"));
        Assert.True(response.StatusCode == HttpStatusCode.Created, await response.Content.ReadAsStringAsync());
        var result = (await response.Content.ReadFromJsonAsync<ContentPackImportResultDto>())!;
        Assert.Equal((PackId, 1, "dnd5e"), (result.Id, result.FormatVersion, result.SystemId));

        var expected = new Dictionary<string, int>
        {
            ["subclasses"] = PackSubclasses().Count(),
            ["feats"] = Feats().Count(),
            ["spells"] = Objects(_pack["spells"]).Count(),
            ["backgrounds"] = Objects(_pack["backgrounds"]).Count(),
            ["races"] = Races.Count(r => r["extends"] is null),
            ["subraces"] = Races.Sum(r => Objects(r["subraces"]).Count()),
            ["raceExtensions"] = Races.Count(r => r["extends"] is not null),
            ["trinkets"] = Objects(_pack["trinkets"]).Count(),
            ["rollTables"] = Objects(_pack["rollTables"]).Count(),
        };
        foreach (var (kind, count) in expected)
        {
            Assert.True(result.Counts.GetValueOrDefault(kind) == count, $"{kind}: imported {result.Counts.GetValueOrDefault(kind)}, the file declares {count}.");
        }

        var options = OptionSets.Sum(s => Objects(s["options"]).Count());
        Assert.True(result.Counts["options"] >= options, $"Options: {result.Counts["options"]} < {options}.");
        var choices = Objects(_pack["classes"]).Sum(c => Objects(c["levelChoices"]).Count()) + PackSubclasses().Sum(x => Objects(x.Subclass["levelChoices"]).Count());
        Assert.True(result.Counts["levelChoices"] >= choices, $"Choices: {result.Counts["levelChoices"]} < {choices}.");
        return result;
    }

    private async Task SubclassesAsync(HttpClient admin)
    {
        foreach (var group in PackSubclasses().GroupBy(x => x.ClassIndex))
        {
            var detail = await GetAsync<ClassDetailDto>(admin, $"{CatalogUrl}/classes/{group.Key}");
            foreach (var (_, subclass) in group)
            {
                var index = Str(subclass, "index");
                var found = Assert.Single(detail.Subclasses, s => s.Index == index);
                Assert.Equal(PackId, found.Source);
                Assert.StartsWith($"{PackId}-", found.Index, StringComparison.Ordinal);
            }
        }
    }

    private async Task OriginsAsync(HttpClient admin)
    {
        if (Races.FirstOrDefault(r => Objects(r["subraces"]).Any()) is { } race)
        {
            var subrace = Objects(race["subraces"]).First();
            var detail = await GetAsync<RaceDetailDto>(admin, $"{CatalogUrl}/races/{Str(race, "extends") ?? Str(race, "index")}");
            var found = Assert.Single(detail.Subraces, s => s.Index == Str(subrace, "index"));
            Assert.Equal(PackId, found.Source);
            Assert.All(Objects(subrace["abilityBonuses"]), b => Assert.Contains(found.AbilityBonuses, x => x.Ability == Str(b, "ability") && x.Bonus == Int(b, "bonus")));
            Assert.All(Objects(subrace["traits"]), t => Assert.Contains(found.Traits, x => x.Name == Str(t, "name")));
            if (subrace["speed"] is not null)
            {
                Assert.Equal(Int(subrace, "speed"), found.Speed);
            }

            if (subrace["grants"] is JsonObject grants)
            {
                Assert.NotNull(found.Grants);
                Assert.All(Strings(grants["weapons"]), w => Assert.Contains(w, found.Grants!.Weapons));
                Assert.All(grants["spells"] as JsonArray ?? [], sp => Assert.Contains(found.Grants!.Spells, x => x.Index == Index(sp)));
            }

            Assert.True(subrace["heightWeight"] is null || found.HeightWeight is not null);
        }

        foreach (var extension in Races.Where(r => r["extends"] is not null && r["heightWeight"] is not null))
        {
            var detail = await GetAsync<RaceDetailDto>(admin, $"{CatalogUrl}/races/{Str(extension, "extends")}");
            Assert.True(detail.HeightWeight is not null, $"{detail.Index} has no height and weight table.");
        }

        if (Races.FirstOrDefault(r => r["extends"] is null) is { } own)
        {
            var detail = await GetAsync<RaceDetailDto>(admin, $"{CatalogUrl}/races/{Str(own, "index")}");
            Assert.Equal(PackId, detail.Source);
            Assert.True(own["choices"] is null || detail.Choices is not null);
            Assert.True(own["heightWeight"] is null || detail.HeightWeight is not null);
            Assert.All(Objects(own["subraces"]), sub => Assert.Contains(detail.Subraces, x => x.Index == Str(sub, "index") && x.Source == PackId));
        }
    }
}
