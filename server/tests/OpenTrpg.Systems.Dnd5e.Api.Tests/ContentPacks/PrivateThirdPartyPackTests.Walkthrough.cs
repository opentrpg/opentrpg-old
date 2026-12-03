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
    private const string PacksUrl = "/api/v1/admin/content-packs";

    private readonly List<string> _notes = [];

    private const string CatalogUrl = "/api/v1/systems/dnd5e/catalog";

    private const string PackFile = "private-third-party";

    private static readonly string[] Abilities = ["str", "dex", "con", "int", "wis", "cha"];

    private static readonly object BaseScores = new { str = 14, dex = 14, con = 14, @int = 14, wis = 14, cha = 14 };

    private static readonly HashSet<string> Volatile = ["id", "campaignId", "characterId", "createdAt", "updatedAt", "ownerUserId", "ownerDisplayName", "at"];

    private async Task<(List<string> Problems, Guid? Id)> WalkAsync(CampaignScenario s, string label, string race, string? subrace, string classIndex, IReadOnlyList<string> auxiliary)
    {
        var problems = new List<string>();
        var level = 1;
        Guid? walked = null;
        try
        {
            var id = await CreateAsync(s, race, subrace, classIndex, problems, label);
            walked = id;
            await CheckAsync(s, id, 1, problems, $"{label}, level 1");

            var pendingAuxiliary = auxiliary.ToList();
            for (level = 2; level <= 20; level++)
            {
                await GrantAsync(s, id);
                var plan = await PlanAsync(s.Player, id, null);
                string? target = null;
                if (pendingAuxiliary.Count > 0)
                {
                    target = pendingAuxiliary.FirstOrDefault(a => plan.Classes.Any(c => c.ClassIndex == a && c.Allowed));
                    var mainLeft = 20 - level + 1 - pendingAuxiliary.Count;
                    if (target is null && mainLeft <= 0)
                    {
                        foreach (var refused in pendingAuxiliary)
                        {
                            var option = plan.Classes.FirstOrDefault(c => c.ClassIndex == refused);
                            problems.Add($"{label}: auxiliary level {refused} is not offered ({option?.Reason ?? "not in the list"}).");
                        }

                        pendingAuxiliary.Clear();
                    }

                    if (target is not null)
                    {
                        pendingAuxiliary.Remove(target);
                        plan = await PlanAsync(s.Player, id, target);
                    }
                }

                var detail = await DetailAsync(s.Player, id);
                var answers = Answers(plan, detail, problems, _notes, $"{label}, level {level} ({plan.ClassIndex} {plan.ClassLevel})");
                var applied = await s.Player.Client.PostAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(id)}/level-up", new
                {
                    classIndex = target,
                    hitPointsRolled = 1,
                    choices = answers,
                });
                if (applied.StatusCode != HttpStatusCode.OK)
                {
                    var asked = string.Join("; ", plan.Choices.Select(c => $"{c.Key} {c.Kind} {c.Required}/{c.Choose}{(c.SubclassIndex is null ? "" : " @" + c.SubclassIndex)}{(c.Requires is null ? "" : $" <- {c.Requires.ChoiceKey}={c.Requires.Index}")}"));
                    problems.Add($"{label}, level {level} ({plan.ClassIndex} {plan.ClassLevel}): {(int)applied.StatusCode} {await applied.Content.ReadAsStringAsync()} | plan: {asked} | answers: {JsonSerializer.Serialize(answers)}");
                    return (problems, walked);
                }

                await ResolveForcedStepsAsync(s, id, problems, $"{label}, level {level}");
                await CheckAsync(s, id, level, problems, $"{label}, level {level}");
            }

            if (pendingAuxiliary.Count > 0)
            {
                problems.Add($"{label}: auxiliary levels not taken: {string.Join(", ", pendingAuxiliary)}.");
            }

            var final = (await DetailAsync(s.Player, id)).System();
            _notes.Add($"{label}: {string.Join(" + ", final.Classes.Select(c => $"{c.ClassIndex} {c.Level}{(c.SubclassIndex is null ? "" : $" ({c.SubclassIndex})")}"))}, {final.Choices.Count} choices, {final.Feats.Count} feats, {final.Spells.Count} spells.");
        }
        catch (Exception exception)
        {
            problems.Add($"{label}, level {level}: {exception.GetType().Name}: {exception.Message}");
        }

        return (problems, walked);
    }

    private async Task<Guid> CreateAsync(CampaignScenario s, string race, string? subrace, string classIndex, List<string> problems, string label)
    {
        var detail = await GetAsync<ClassDetailDto>(s.Player.Client, $"{CatalogUrl}/classes/{classIndex}");
        var raceDetail = await GetAsync<RaceDetailDto>(s.Player.Client, $"{CatalogUrl}/races/{race}");
        var background = (await GetAsync<List<BackgroundDto>>(s.Player.Client, $"{CatalogUrl}/backgrounds")).First();
        var subraceDetail = subrace is null ? null : raceDetail.Subraces.Single(x => x.Index == subrace);

        var backgroundSkills = background.SkillProficiencies.Select(SkillIndex).ToHashSet(StringComparer.Ordinal);
        var classSkills = detail.SkillChoices.From.Select(SkillIndex).Where(k => !backgroundSkills.Contains(k)).Take(detail.SkillChoices.Choose).ToList();
        var proficiencies = detail.SavingThrows.Select(a => new { type = "SavingThrow", key = a.Trim().ToLowerInvariant()[..3], expertise = false, source = "Class" })
            .Concat(classSkills.Select(k => new { type = "Skill", key = k, expertise = false, source = "Class" }))
            .Concat(backgroundSkills.Select(k => new { type = "Skill", key = k, expertise = false, source = "Background" }))
            .Concat(raceDetail.Languages.Select(l => new { type = "Language", key = l, expertise = false, source = "Race" }))
            .ToList();

        var first = detail.Levels.FirstOrDefault(l => l.Level == 1);
        var spells = new List<object>();
        if (detail.IsSpellcaster && first is not null)
        {
            var cantrips = first.CantripsKnown ?? 0;
            var known = first.SpellsKnown ?? (detail.Spellcasting is null ? PreparedAtLevelOne(classIndex) : 0);
            if (cantrips > 0)
            {
                spells.AddRange((await SpellsAsync(s, classIndex, 0)).Take(cantrips).Select(i => new { spellIndex = i, classIndex, isPrepared = true }));
            }

            if (known > 0)
            {
                spells.AddRange((await SpellsAsync(s, classIndex, 1)).Take(known).Select(i => new { spellIndex = i, classIndex, isPrepared = true }));
            }
        }

        var subclass = detail.SubclassLevel == 1 ? detail.Subclasses.FirstOrDefault()?.Index : null;
        var character = await s.Player.CreateCharacterAsync(s.CampaignId, "Recorrido");
        var patch = await s.Player.Client.PatchAsJsonAsync($"{ItemTestHelpers.Dnd5eCharacterUrl(character.Id)}/sheet", new
        {
            raceIndex = race,
            subraceIndex = subrace,
            backgroundIndex = background.Index,
            applyRacialBonuses = true,
            baseAbilities = BaseScores,
            classes = new[] { new { classIndex, subclassIndex = subclass, level = 1 } },
            proficiencies,
            spells,
        });
        Assert.True(patch.StatusCode == HttpStatusCode.OK, $"{label}: sheet {(int)patch.StatusCode} {await patch.Content.ReadAsStringAsync()}");

        var origin = await GetAsync<OriginChoicesDto>(s.Player.Client, OriginUrl(character.Id));
        var originAnswers = OriginAnswers(origin, await DetailAsync(s.Player, character.Id), problems, _notes, $"{label}, origen");
        if (originAnswers.Count > 0)
        {
            var saved = await s.Player.Client.PutAsJsonAsync(OriginUrl(character.Id), new { choices = originAnswers });
            Assert.True(saved.StatusCode == HttpStatusCode.OK, $"{label}: origin {(int)saved.StatusCode} {await saved.Content.ReadAsStringAsync()}");
            var complete = (await saved.Content.ReadFromJsonAsync<OriginChoicesDto>())!;
            if (!complete.Complete)
            {
                problems.Add($"{label}: origin choices are still incomplete: {string.Join(", ", complete.Choices.Where(c => c.Required > c.Selected.Count).Select(c => c.Key))}.");
            }
        }

        var activated = await s.Dm.Client.PostAsync($"{ItemTestHelpers.CharacterUrl(character.Id)}/activate", null);
        Assert.True(activated.StatusCode == HttpStatusCode.OK, $"{label}: activate {(int)activated.StatusCode} {await activated.Content.ReadAsStringAsync()}");
        await ResolveForcedStepsAsync(s, character.Id, problems, $"{label}, creación");
        return character.Id;
    }

    private static int PreparedAtLevelOne(string classIndex) => classIndex switch
    {
        "wizard" => 6,
        "cleric" or "druid" => 3,
        _ => 0,
    };

    private static async Task<List<string>> SpellsAsync(CampaignScenario s, string classIndex, int level) =>
        (await GetAsync<PagedResult<SpellSummaryDto>>(s.Player.Client, $"{CatalogUrl}/spells?class={classIndex}&level={level}&pageSize=200"))
            .Items.Select(x => x.Index).ToList();
}
