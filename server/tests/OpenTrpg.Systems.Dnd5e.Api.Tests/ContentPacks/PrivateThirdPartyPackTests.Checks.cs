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

public partial class PrivateThirdPartyPackTests
{
    private async Task ResolveForcedStepsAsync(CampaignScenario s, Guid id, List<string> problems, string where)
    {
        var detail = await DetailAsync(s.Player, id);
        if (detail.SpellPreparationPending)
        {
            var preparation = await GetAsync<SpellPreparationDto>(s.Player.Client, $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spell-preparation");
            HttpResponseMessage prepared;
            if (preparation.CanKeep)
            {
                prepared = await s.Player.Client.PostAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spell-preparation/keep", null);
            }
            else
            {
                var request = preparation.Classes.Select(c => new
                {
                    classIndex = c.ClassIndex,
                    spells = c.Prepared.Where(p => c.Candidates.Any(x => x.Index == p))
                        .Concat(c.Candidates.Select(x => x.Index).Where(i => !c.Prepared.Contains(i)))
                        .Take(c.Max)
                        .ToArray(),
                }).ToArray();
                prepared = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/spell-preparation", new { classes = request });
            }

            if (prepared.StatusCode != HttpStatusCode.OK)
            {
                problems.Add($"{where}: prepare spells {(int)prepared.StatusCode} {await prepared.Content.ReadAsStringAsync()}");
            }

            detail = await DetailAsync(s.Player, id);
        }

        var system = detail.System();
        if (system.CompanionPending && system.CompanionFeature is { } feature)
        {
            var filter = feature.Creatures.Filter;
            var cr = Math.Min(feature.Group.ChallengeBudget ?? filter?.MaxChallengeRating ?? 30, filter?.MaxChallengeRating ?? 30);
            var creature = feature.Creatures.Options.FirstOrDefault(c => c.ChallengeRating <= cr)?.Index;
            if (creature is null && filter is not null)
            {
                var beasts = await GetAsync<List<CreatureSummaryDto>>(s.Player.Client, $"{CatalogUrl}/creatures?type={filter.Types[0]}&maxCr={cr.ToString(System.Globalization.CultureInfo.InvariantCulture)}");
                creature = beasts.FirstOrDefault(b => b.ChallengeRating <= cr && (filter.Sizes.Count == 0 || filter.Sizes.Contains(b.Size, StringComparer.OrdinalIgnoreCase)))?.Index;
            }

            if (creature is null)
            {
                problems.Add($"{where}: companion feature {feature.FeatureIndex} has no eligible creature.");
                return;
            }

            var chosen = await s.Player.Client.PutAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/companion", new
            {
                beastIndex = creature,
                name = "Companion",
                ability = feature.AbilityChoice?.From[0],
                archetype = feature.Archetypes.FirstOrDefault()?.Key,
            });
            if (chosen.StatusCode != HttpStatusCode.OK)
            {
                problems.Add($"{where}: choose companion {creature} {(int)chosen.StatusCode} {await chosen.Content.ReadAsStringAsync()}");
            }
        }
    }

    private async Task CheckAsync(CampaignScenario s, Guid id, int level, List<string> problems, string where)
    {
        var detail = await DetailAsync(s.Player, id);
        var system = detail.System();
        if (system.Sheet.TotalLevel != level)
        {
            problems.Add($"{where}: total level {system.Sheet.TotalLevel}.");
        }

        foreach (var invalid in system.InvalidChoices)
        {
            problems.Add($"{where}: invalid choice {invalid.Key}/{invalid.Item.Index}: {invalid.Reason}");
        }

        var pending = new List<string>();
        if (system.PendingLevelUpTo is not null)
        {
            pending.Add("level-up");
        }

        if (system.SpellPreparationPending)
        {
            pending.Add("spell preparation");
        }

        if (system.CompanionPending)
        {
            pending.Add("companion");
        }

        if (system.RestRollsPending)
        {
            pending.Add("rest rolls");
        }

        if (system.CatalogMissing)
        {
            pending.Add("content missing from the catalog");
        }

        if (pending.Count > 0)
        {
            problems.Add($"{where}: pending {string.Join(", ", pending)}.");
        }

        var invalidChoices = await GetAsync<InvalidChoicesDto>(s.Player.Client, $"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/invalid-choices");
        if (invalidChoices.Invalid.Count > 0 && system.InvalidChoices.Count == 0)
        {
            problems.Add($"{where}: /invalid-choices lists {invalidChoices.Invalid.Count} choices the sheet does not show.");
        }
    }
}
