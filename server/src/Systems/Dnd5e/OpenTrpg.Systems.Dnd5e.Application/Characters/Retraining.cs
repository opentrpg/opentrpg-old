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

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

// Changing an Ability Score Improvement or feat taken at an earlier level: GET/POST /characters/{id}/retraining.
// DMs and the owner of a draft change it at once; the owner of an active character asks the DM (RetrainChoice).

/// <summary>A feat that can replace the current pick, and why not when it is not eligible.</summary>
/// <param name="AbilityIncrease">The ability the feat raises (any when <c>From</c> is empty), or null; same shape as the level-up options.</param>
public sealed record RetrainFeatDto(string Index, string Name, IReadOnlyList<string> Description, string? PrerequisitesText, bool Eligible, string? Reason, AbilityIncreaseDto? AbilityIncrease);

/// <summary>An "Ability Score Improvement or feat" choice already made: what it is now and what it can become.</summary>
/// <param name="Asi">Current improvement ("str" → 2), or null when it is a feat.</param>
/// <param name="Feat">Current feat, or null when it is an improvement.</param>
/// <param name="AbilityScores">Current scores without this choice, and the highest each may reach.</param>
public sealed record RetrainChoiceDto(
    Guid ChoiceId,
    string ClassIndex,
    int Level,
    string Label,
    IReadOnlyDictionary<string, int>? Asi,
    ChoiceItemDto? Feat,
    string? Ability,
    IReadOnlyDictionary<string, int> AbilityScores,
    IReadOnlyDictionary<string, int> AbilityMax,
    IReadOnlyList<RetrainFeatDto> Feats);

public sealed record RetrainingDto(Guid CharacterId, IReadOnlyList<RetrainChoiceDto> Choices);

/// <summary>
/// Body of <c>POST /characters/{id}/retraining</c>: the choice and its new answer, either <see cref="Asi"/>
/// (two points: <c>{"str":2}</c> or <c>{"str":1,"dex":1}</c>) or <see cref="Feat"/> (with <see cref="Ability"/> when the
/// feat raises one of several).
/// </summary>
public sealed record RetrainRequest(Guid ChoiceId, IReadOnlyDictionary<string, int>? Asi, string? Feat, string? Ability);

/// <summary>Outcome: applied (<see cref="Character"/>) or sent to the DM (<see cref="ChangeRequest"/>).</summary>
public sealed record RetrainResult(CharacterDetailDto? Character, ChangeRequestDto? ChangeRequest);

/// <summary>Payload of a <see cref="Dnd5eChangeRequestTypes.RetrainChoice"/> request; <see cref="Summary"/> says it in words.</summary>
public sealed record RetrainPayload(Guid ChoiceId, IReadOnlyDictionary<string, int>? Asi, string? Feat, string? Ability, string Label, string Summary)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public string ToJson() => JsonSerializer.Serialize(this, Json);

    public static RetrainPayload Parse(string json) =>
        JsonSerializer.Deserialize<RetrainPayload>(json, Json) ?? throw AppException.Validation("payload", "La solicitud no es válida.");
}

/// <summary>Lists the retrainable choices of a character and applies a new answer to one.</summary>
public sealed class RetrainingPlanner(ICatalogRepository catalog, CatalogScopeContext scope, ICharacterSheetService sheets)
{
    private const int AsiPoints = 2;
    private const int DefaultAbilityMax = 20;

    /// <summary>The "improvement or feat" choices of the classes, newest level last.</summary>
    public static IEnumerable<CharacterChoice> Retrainable(Dnd5eCharacter character) => character.Choices
        .Where(c => c.ClassIndex is not null && c.Selection.Kind == nameof(LevelChoiceKind.AsiOrFeat) && c.Selection.Replaced.Count == 0)
        .Where(c => c.Selection.Asi is { Count: > 0 } || c.Selection.Feat is not null)
        .OrderBy(c => c.ClassIndex, StringComparer.Ordinal)
        .ThenBy(c => c.Level);

    public async Task<RetrainingDto> PlanAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var sheet = await sheets.CalculateAsync(character, cancellationToken);
        var feats = (await catalog.ListOptionsBySetAsync([OptionSets.Feats], cancellationToken))
            .Where(o => scope.Allows(o.Source) && !o.CreationOnly && !o.Starter)
            .GroupBy(o => o.Index, StringComparer.Ordinal)
            .Select(g => g.First())
            .OrderBy(o => o.Name, StringComparer.Ordinal)
            .ToList();
        var byIndex = feats.ToDictionary(o => o.Index, StringComparer.Ordinal);

        var choices = new List<RetrainChoiceDto>();
        foreach (var choice in Retrainable(character))
        {
            var selection = choice.Selection;
            var own = selection.Feat?.Index;
            var picks = character.ActivePicks().Select(p => p.Item.Index).Where(i => i != own).ToHashSet(StringComparer.Ordinal);
            var scores = ScoresWithout(sheet, selection);
            var options = feats.Select(o =>
                {
                    var reason = o.Index != own && picks.Contains(o.Index) && !o.Repeatable ? "Ya tienes esta dote."
                        : o.Choices.Count > 0 ? "Tiene elecciones propias: elígela al subir de nivel."
                        : ChoiceValidity.WhyNot(o, character, sheet, choice.ClassIndex, picks, byIndex.GetValueOrDefault, own is null ? null : selection.Feat?.Name);
                    return new RetrainFeatDto(o.Index, o.Name, o.Description, o.PrerequisitesText, reason is null, reason,
                        o.AbilityIncrease is { } up ? new AbilityIncreaseDto(up.Amount, up.From) : null);
                })
                .ToList();
            choices.Add(new RetrainChoiceDto(
                choice.Id,
                choice.ClassIndex!,
                choice.Level,
                Label(choice),
                selection.Asi,
                selection.Feat is { } feat ? ChoiceItemDto.From(feat) : null,
                selection.Ability,
                scores,
                Abilities.All.ToDictionary(a => a, a => Max(sheet, a), StringComparer.Ordinal),
                options));
        }

        return new RetrainingDto(character.Id, choices);
    }

    /// <summary>"Nivel 4 de fighter".</summary>
    public static string Label(CharacterChoice choice) => $"Nivel {choice.Level} de {choice.ClassIndex}";

    private static int Max(CharacterSheet sheet, string ability) =>
        sheet.AbilityMaxScores.TryGetValue(ability, out var max) ? max : DefaultAbilityMax;

    /// <summary>The scores the sheet shows minus what <paramref name="selection"/> adds.</summary>
    private static Dictionary<string, int> ScoresWithout(CharacterSheet sheet, ChoiceSelection selection) =>
        Abilities.All.ToDictionary(
            a => a,
            a => sheet.Abilities[a].Score
                - (selection.Asi?.GetValueOrDefault(a) ?? 0)
                - (selection.Feat is not null && selection.Ability == a ? 1 : 0),
            StringComparer.Ordinal);

    /// <summary>
    /// Checks <paramref name="request"/> against the plan and returns the new selection and its summary
    /// ("+2 Fuerza", "Dote: X (+1 Fuerza)"). Throws a validation error in Spanish when it is not allowed.
    /// </summary>
    public async Task<(CharacterChoice Choice, ChoiceSelection Selection, string Summary)> ValidateAsync(
        Dnd5eCharacter character, RetrainRequest request, CancellationToken cancellationToken)
    {
        var choice = Retrainable(character).FirstOrDefault(c => c.Id == request.ChoiceId)
            ?? throw AppException.NotFound("No hay una mejora o dote con ese identificador.");
        var plan = (await PlanAsync(character, cancellationToken)).Choices.Single(c => c.ChoiceId == choice.Id);
        var old = choice.Selection;
        var hasAsi = request.Asi is { Count: > 0 };
        var hasFeat = !string.IsNullOrWhiteSpace(request.Feat);
        if (hasAsi == hasFeat)
        {
            throw AppException.Validation("asi", "Elige una mejora de característica o una dote.");
        }

        if (hasAsi)
        {
            var asi = request.Asi!.Where(p => p.Value != 0).ToDictionary(p => p.Key.Trim().ToLowerInvariant(), p => p.Value, StringComparer.Ordinal);
            if (asi.Keys.Any(a => !Abilities.IsValid(a)) || asi.Values.Any(v => v is < 1 or > AsiPoints) || asi.Values.Sum() != AsiPoints)
            {
                throw AppException.Validation("asi", "La mejora reparte 2 puntos: +2 a una característica o +1 a dos.");
            }

            foreach (var (ability, points) in asi)
            {
                if (plan.AbilityScores[ability] + points > plan.AbilityMax[ability])
                {
                    throw AppException.Validation("asi", $"{BreakdownLabels.Ability(ability)} no puede pasar de {plan.AbilityMax[ability]}.");
                }
            }

            var summary = string.Join(", ", asi.Select(p => $"+{p.Value} {BreakdownLabels.Ability(p.Key)}"));
            return (choice, new ChoiceSelection { Kind = old.Kind, Name = old.Name, SetId = old.SetId, Asi = asi }, summary);
        }

        var index = LevelUpPlanner.NormalizeIndex(request.Feat!);
        var feat = plan.Feats.FirstOrDefault(f => f.Index == index)
            ?? throw AppException.Validation("feat", $"«{request.Feat}» no es una dote que se pueda elegir.");
        if (!feat.Eligible)
        {
            throw AppException.Validation("feat", $"«{feat.Name}» no se puede elegir: {feat.Reason}");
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
                throw AppException.Validation("ability", $"«{feat.Name}»: elige la característica que sube ({(from.Count == 0 ? "cualquiera" : string.Join(", ", from))}).");
            }

            if (plan.AbilityScores[raised] + amount > plan.AbilityMax[raised])
            {
                throw AppException.Validation("ability", $"{BreakdownLabels.Ability(raised)} no puede pasar de {plan.AbilityMax[raised]}.");
            }
        }

        var text = raised is null ? $"Dote: {feat.Name}" : $"Dote: {feat.Name} (+{amount} {BreakdownLabels.Ability(raised)})";
        return (choice, new ChoiceSelection { Kind = old.Kind, Name = old.Name, SetId = old.SetId ?? OptionSets.Feats, Feat = new ChoiceItem(feat.Index, feat.Name), Ability = raised }, text);
    }

    /// <summary>"+2 Fuerza" or "Dote: X (+1 Fuerza)": what <paramref name="selection"/> is now.</summary>
    public static string Describe(ChoiceSelection selection) => selection.Feat is { } feat
        ? selection.Ability is { } ability ? $"Dote: {feat.Name} (+1 {BreakdownLabels.Ability(ability)})" : $"Dote: {feat.Name}"
        : string.Join(", ", (selection.Asi ?? new Dictionary<string, int>()).Select(p => $"+{p.Value} {BreakdownLabels.Ability(p.Key)}"));

    /// <summary>Swaps the answer of the choice and syncs what the old and new feats grant; the caller saves.</summary>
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

/// <summary>GET and POST of the retraining: the DM and the owner of a draft change at once, the owner of an active character asks.</summary>
public sealed class RetrainingHandler(
    Dnd5eCharacterLoader loader,
    RetrainingPlanner planner,
    ICharacterSheetService sheets,
    IChangeRequestRepository changeRequests,
    IUnitOfWork unitOfWork,
    ICampaignNotifier notifier,
    IDateTimeProvider clock)
{
    public async Task<RetrainingDto> GetAsync(Guid currentUserId, Guid characterId, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        loaded.Character.ResolveSheetEdit(currentUserId, loaded.IsDm);
        return await planner.PlanAsync(loaded.Character, cancellationToken);
    }

    public async Task<RetrainResult> RetrainAsync(Guid currentUserId, Guid characterId, RetrainRequest request, CancellationToken cancellationToken = default)
    {
        var loaded = await loader.LoadAsync(characterId, currentUserId, cancellationToken);
        var character = loaded.Character;
        var mode = character.ResolveSheetEdit(currentUserId, loaded.IsDm);
        var now = clock.UtcNow;
        if (mode == SheetEditMode.Direct)
        {
            await planner.ApplyAsync(character, request, now, cancellationToken);
            await unitOfWork.SaveChangesAsync(cancellationToken);
            await notifier.CharacterUpdatedAsync(character.CampaignId, character.Id, now, cancellationToken);
            return new RetrainResult(await sheets.BuildDetailAsync(character, cancellationToken), null);
        }

        var (choice, _, summary) = await planner.ValidateAsync(character, request, cancellationToken);
        var label = RetrainingPlanner.Label(choice);
        var changeRequest = ChangeRequest.Create(
            character.CampaignId,
            character.Id,
            currentUserId,
            Dnd5eChangeRequestTypes.RetrainChoice,
            new RetrainPayload(choice.Id, request.Asi, request.Feat, request.Ability, label, summary).ToJson(),
            now,
            new RetrainPayload(choice.Id, null, null, null, label, RetrainingPlanner.Describe(choice.Selection)).ToJson());
        changeRequests.Add(changeRequest);
        await unitOfWork.SaveChangesAsync(cancellationToken);
        await notifier.ChangeRequestUpdatedAsync(character.CampaignId, character.Id, changeRequest.Id, now, cancellationToken);
        var view = (await changeRequests.ListViewsAsync(new ChangeRequestQuery(Id: changeRequest.Id), cancellationToken)).Single();
        return new RetrainResult(null, ChangeRequestDto.From(view));
    }

    /// <summary>Applies an approved <see cref="Dnd5eChangeRequestTypes.RetrainChoice"/> request (checked again: the character may have changed).</summary>
    public Task ApplyApprovedAsync(Dnd5eCharacter character, string payloadJson, DateTimeOffset now, CancellationToken cancellationToken)
    {
        var payload = RetrainPayload.Parse(payloadJson);
        return planner.ApplyAsync(character, new RetrainRequest(payload.ChoiceId, payload.Asi, payload.Feat, payload.Ability), now, cancellationToken);
    }
}
