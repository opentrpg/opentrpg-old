using OpenTrpg.Core.Domain.Catalog;
using System.Text.Json;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record RetrainPayload(Guid ChoiceId, IReadOnlyDictionary<string, int>? Asi, string? Feat, string? Ability, string Label, string Summary)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public string ToJson() => JsonSerializer.Serialize(this, Json);

    public static RetrainPayload Parse(string json) =>
        JsonSerializer.Deserialize<RetrainPayload>(json, Json) ?? throw AppException.Validation("payload", Strings.CharRetrainRequestInvalid);
}

public sealed class RetrainingPlanner(ICatalogRepository catalog, CatalogScopeContext scope, ICharacterSheetService sheets, IContentTextSource texts)
{
    private const int AsiPoints = 2;
    private const int DefaultAbilityMax = 20;

    public static IEnumerable<CharacterChoice> Retrainable(Dnd5eCharacter character) => character.Choices
        .Where(c => c.ClassIndex is not null && c.Selection.Kind == nameof(LevelChoiceKind.AsiOrFeat) && c.Selection.Replaced.Count == 0)
        .Where(c => c.Selection.Asi is { Count: > 0 } || c.Selection.Feat is not null)
        .OrderBy(c => c.ClassIndex, StringComparer.Ordinal)
        .ThenBy(c => c.Level);

    public async Task<RetrainingDto> PlanAsync(Dnd5eCharacter character, CancellationToken cancellationToken) =>
        await PlanAsync(character, await texts.GetAsync(cancellationToken), cancellationToken);

    private async Task<RetrainingDto> PlanAsync(Dnd5eCharacter character, ContentTexts resolved, CancellationToken cancellationToken)
    {
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var feats = (await catalog.ListOptionsBySetAsync([OptionSets.Feats], cancellationToken))
            .Where(o => scope.Allows(o.Source) && !o.CreationOnly && !o.Starter)
            .GroupBy(o => o.Index, StringComparer.Ordinal)
            .Select(g => g.First())
            .OrderBy(o => o.Name, StringComparer.Ordinal)
            .ToList();
        var byIndex = feats.ToDictionary(o => o.Index, StringComparer.Ordinal);
        var classNames = await ClassNamesAsync(character, resolved, cancellationToken);
        var names = (await PrerequisiteNames.LoadAsync(catalog, feats.Select(o => o.Prerequisites), feats, cancellationToken, character.Classes.Select(c => c.ClassIndex))).In(resolved);

        var choices = new List<RetrainChoiceDto>();
        foreach (var choice in Retrainable(character))
        {
            var selection = choice.Selection;
            var own = selection.Feat?.Index;
            var picks = character.ActivePicks().Select(p => p.Item.Index).Where(i => i != own).ToHashSet(StringComparer.Ordinal);
            var scores = ScoresWithout(sheet, selection);
            var options = feats.Select(o =>
                {
                    var reason = o.Index != own && picks.Contains(o.Index) && !o.Repeatable ? Strings.CharOriginFeatAlreadyHave
                        : o.Choices.Any(c => c.LinkedTo is not { IsSame: true }) ? Strings.CharRetrainFeatHasChoices
                        : ChoiceValidity.WhyNot(o, character, sheet, choice.ClassIndex, picks, byIndex.GetValueOrDefault, optionName: names);
                    var t = resolved.For(o.Source, o.LocalizedJson);
                    var name = t.Named("name", o.Name);
                    return new RetrainFeatDto(o.Index, name.Name, t.Paragraphs("description", o.Description), t.NullableText("prerequisitesText", o.PrerequisitesText), reason is null, reason,
                        o.AbilityIncrease is { } up ? new AbilityIncreaseDto(up.Amount, up.From) : null)
                    {
                        OriginalName = name.OriginalName,
                    };
                })
                .ToList();
            choices.Add(new RetrainChoiceDto(
                choice.Id,
                choice.ClassIndex!,
                choice.Level,
                Label(choice, classNames),
                selection.Asi,
                selection.Feat is { } feat ? ChoiceItemDto.From(feat) : null,
                selection.Ability,
                scores,
                Abilities.All.ToDictionary(a => a, a => Max(sheet, a), StringComparer.Ordinal),
                options));
        }

        return new RetrainingDto(character.Id, choices);
    }

    public async Task<string> LabelAsync(Dnd5eCharacter character, CharacterChoice choice, CancellationToken cancellationToken) =>
        Label(choice, await ClassNamesAsync(character, await texts.GetAsync(cancellationToken), cancellationToken));

    private static string Label(CharacterChoice choice, IReadOnlyDictionary<string, string> classNames) =>
        string.Format(Strings.CharRetrainLabel, choice.Level, classNames.GetValueOrDefault(choice.ClassIndex!, choice.ClassIndex!));

    private async Task<Dictionary<string, string>> ClassNamesAsync(Dnd5eCharacter character, ContentTexts resolved, CancellationToken cancellationToken) =>
        (await catalog.ListClassesByIndexAsync([.. character.Classes.Select(c => c.ClassIndex)], cancellationToken))
            .GroupBy(c => c.Index, StringComparer.Ordinal)
            .ToDictionary(g => g.Key, g => SheetCatalog.NameOf(g.First(), resolved), StringComparer.Ordinal);

    private static int Max(CharacterSheet sheet, string ability) =>
        sheet.AbilityMaxScores.TryGetValue(ability, out var max) ? max : DefaultAbilityMax;

    private static Dictionary<string, int> ScoresWithout(CharacterSheet sheet, ChoiceSelection selection) =>
        Abilities.All.ToDictionary(
            a => a,
            a => sheet.Abilities[a].Score
                - (selection.Asi?.GetValueOrDefault(a) ?? 0)
                - (selection.Feat is not null && selection.Ability == a ? 1 : 0),
            StringComparer.Ordinal);

    public async Task<(CharacterChoice Choice, ChoiceSelection Selection, string Summary)> ValidateAsync(
        Dnd5eCharacter character, RetrainRequest request, CancellationToken cancellationToken)
    {
        var choice = Retrainable(character).FirstOrDefault(c => c.Id == request.ChoiceId)
            ?? throw AppException.NotFound(Strings.CharRetrainNotFound);
        var plan = (await PlanAsync(character, ContentTexts.Originals, cancellationToken)).Choices.Single(c => c.ChoiceId == choice.Id);
        var old = choice.Selection;
        var hasAsi = request.Asi is { Count: > 0 };
        var hasFeat = !string.IsNullOrWhiteSpace(request.Feat);
        if (hasAsi == hasFeat)
        {
            throw AppException.Validation("asi", Strings.CharRetrainChooseAsiOrFeat);
        }

        if (hasAsi)
        {
            var asi = request.Asi!.Where(p => p.Value != 0).ToDictionary(p => p.Key.Trim().ToLowerInvariant(), p => p.Value, StringComparer.Ordinal);
            if (asi.Keys.Any(a => !Abilities.IsValid(a)) || asi.Values.Any(v => v is < 1 or > AsiPoints) || asi.Values.Sum() != AsiPoints)
            {
                throw AppException.Validation("asi", Strings.CharRetrainAsiPoints);
            }

            foreach (var (ability, points) in asi)
            {
                if (plan.AbilityScores[ability] + points > plan.AbilityMax[ability])
                {
                    throw AppException.Validation("asi", string.Format(Strings.CharRetrainAbilityCap, BreakdownLabels.Ability(ability), plan.AbilityMax[ability]));
                }
            }

            var summary = string.Join(", ", asi.Select(p => $"+{p.Value} {BreakdownLabels.Ability(p.Key)}"));
            return (choice, new ChoiceSelection { Kind = old.Kind, Name = old.Name, SetId = old.SetId, Asi = asi }, summary);
        }

        var index = LevelUpPlanner.NormalizeIndex(request.Feat!);
        var feat = plan.Feats.FirstOrDefault(f => f.Index == index)
            ?? throw AppException.Validation("feat", string.Format(Strings.CharRetrainFeatNotPickable, request.Feat));
        if (!feat.Eligible)
        {
            throw AppException.Validation("feat", string.Format(Strings.CharRetrainFeatCannotChoose, feat.Name, feat.Reason));
        }

        string? raised = null;
        var amount = 1;
        if (feat.AbilityIncrease is { } increase)
        {
            var from = increase.From;
            amount = increase.Amount;
            raised = request.Ability?.Trim().ToLowerInvariant() ?? (from.Count == 1 ? from[0] : null);
            if (raised is null || !Abilities.IsValid(raised) || (from.Count > 0 && !from.Contains(raised, StringComparer.Ordinal)))
            {
                throw AppException.Validation("ability", string.Format(Strings.CharFeatPickAbility, feat.Name, (from.Count == 0 ? Strings.CharWordAny : string.Join(", ", from))));
            }

            if (plan.AbilityScores[raised] + amount > plan.AbilityMax[raised])
            {
                throw AppException.Validation("ability", string.Format(Strings.CharRetrainAbilityCap, BreakdownLabels.Ability(raised), plan.AbilityMax[raised]));
            }
        }

        var text = raised is null ? string.Format(Strings.CharRetrainFeat, feat.Name) : string.Format(Strings.CharRetrainFeatWithAbility, feat.Name, amount, BreakdownLabels.Ability(raised));
        return (choice, new ChoiceSelection { Kind = old.Kind, Name = old.Name, SetId = old.SetId ?? OptionSets.Feats, Feat = new ChoiceItem(feat.Index, feat.Name), Ability = raised }, text);
    }

    public static string Describe(ChoiceSelection selection) => selection.Feat is { } feat
        ? selection.Ability is { } ability ? string.Format(Strings.CharRetrainFeatPlusOne, feat.Name, BreakdownLabels.Ability(ability)) : string.Format(Strings.CharRetrainFeat, feat.Name)
        : string.Join(", ", (selection.Asi ?? new Dictionary<string, int>()).Select(p => $"+{p.Value} {BreakdownLabels.Ability(p.Key)}"));

    public async Task ApplyAsync(Dnd5eCharacter character, RetrainRequest request, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var (choice, selection, _) = await ValidateAsync(character, request, cancellationToken);
        var replaced = choice.Selection.Feat is { } oldFeat ? new[] { oldFeat.Index } : [];
        character.RemoveLevelChoice(choice, now);
        character.RecordChoice(choice.Level, choice.ClassIndex!, choice.Key, selection, now);
        await ChoiceGrants.ApplyAsync(catalog, character, replaced, now, cancellationToken);
        await sheets.RecalculateAsync(character, cancellationToken);
    }
}
