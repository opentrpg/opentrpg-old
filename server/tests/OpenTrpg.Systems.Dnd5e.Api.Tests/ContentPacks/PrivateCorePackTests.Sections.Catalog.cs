using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public partial class PrivateCorePackTests
{
    private async Task BackgroundAsync(HttpClient admin)
    {
        var declared = Objects(_pack["backgrounds"]).ToList();
        if (declared.Count == 0)
        {
            return;
        }

        var backgrounds = await GetAsync<List<BackgroundDto>>(admin, $"{CatalogUrl}/backgrounds");
        Assert.Equal(declared.Count, backgrounds.Count(b => b.Source == PackId));
        var first = declared[0];
        var found = Assert.Single(backgrounds, b => b.Index == Str(first, "index"));
        var skills = Objects(first["choices"]?["skills"]).SelectMany(g => Strings(g["fixed"])).Order(StringComparer.Ordinal).ToList();
        var actual = (found.Choices?.Skills ?? []).SelectMany(g => g.Fixed).Select(f => f.Index).Order(StringComparer.Ordinal).ToList();
        Assert.Equal(skills, actual);
        if (first["personality"] is JsonObject personality)
        {
            Assert.NotNull(found.Personality);
            int Count(string list) => (personality[list] as JsonArray)?.Count ?? 0;
            Assert.Equal(
                (Count("traits"), Count("ideals"), Count("bonds"), Count("flaws")),
                (found.Personality!.Traits.Count, found.Personality.Ideals.Count, found.Personality.Bonds.Count, found.Personality.Flaws.Count));
        }

        Assert.True(first["startingEquipment"] is null || found.StartingEquipment is not null);
    }

    private async Task SpellAsync(HttpClient admin)
    {
        if (Objects(_pack["spells"]).FirstOrDefault() is not { } spell)
        {
            return;
        }

        var detail = await GetAsync<SpellDetailDto>(admin, $"{CatalogUrl}/spells/{Str(spell, "index")}");
        Assert.Equal(PackId, detail.Source);
        Assert.Equal(Int(spell, "level"), detail.Level);
        Assert.Equal(Str(spell, "school"), detail.School, StringComparer.OrdinalIgnoreCase);
        var concentration = spell["concentration"] is JsonValue flag && flag.TryGetValue<bool>(out var value)
            ? value
            : (Str(spell, "duration") ?? string.Empty).StartsWith("Concentration", StringComparison.OrdinalIgnoreCase);
        Assert.Equal(concentration, detail.Concentration);
        Assert.All(Strings(spell["classes"]), c => Assert.Contains(c, detail.ClassIndexes));
    }

    private async Task ExpandedListAsync(HttpClient admin)
    {
        if (PackSubclasses().FirstOrDefault(x => Objects(x.Subclass["expandedSpellList"]).Any()) is not { Subclass: not null } found)
        {
            return;
        }

        var subclass = Str(found.Subclass, "index");
        var spellIndex = Str(Objects(found.Subclass["expandedSpellList"]).First(), "index");
        var detail = await GetAsync<SpellDetailDto>(admin, $"{CatalogUrl}/spells/{spellIndex}");
        Assert.Contains(detail.ExpandedBy, e => e.SubclassIndex == subclass && e.ClassIndex == found.ClassIndex);
        var expanding = PackSubclasses().Count(x => Objects(x.Subclass["expandedSpellList"]).Any(e => Str(e, "index") == spellIndex));
        Assert.Equal(expanding, detail.ExpandedBy.Count(e => e.Source == PackId));
    }

    private async Task TrinketsAsync(HttpClient admin, ContentPackImportResultDto result)
    {
        var rolls = Objects(_pack["trinkets"]).Select(t => Int(t, "roll")).Distinct().Order().ToList();
        if (rolls.Count == 0)
        {
            return;
        }

        Assert.Equal(rolls.Count, result.Counts["trinkets"]);
        var trinkets = await GetAsync<List<TrinketDto>>(admin, $"{CatalogUrl}/trinkets");
        Assert.Equal(rolls, trinkets.Select(t => t.Roll));
    }
}
