using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CompanionOwner(Dnd5eCharacter Character, CharacterSheet Sheet, CompanionGrant? Grant)
{
    public bool Roll => Character.HpMode == HpMode.Roll;

    public string? ClassName { get; init; }

    public CompanionVariables For(CompanionBeast beast, string? ability = null, IReadOnlyDictionary<string, int>? bonuses = null) =>
        new(new PanelVariables(Sheet, Grant?.ClassIndex ?? string.Empty, Grant?.ClassLevel ?? 0), beast, ability)
        {
            AbilityBonuses = bonuses ?? new Dictionary<string, int>(),
        };

    public CompanionVariables Group => For(CompanionPlanner.EmptyBeast);
}

public sealed partial class CompanionPlanner(ICatalogRepository catalog, ICreatureCatalog beasts, ICharacterCompanionRepository companions, IServiceProvider services)
{
    private static readonly CompanionRule NoFeature = new();

    public static CompanionBeast EmptyBeast { get; } = new(string.Empty, string.Empty, string.Empty, 0, 10, 1, new Dictionary<string, int>(), new Dictionary<string, int>(), []);

    public static AppException NoCompanionFeature() =>
        AppException.Conflict(Strings.CharCompanionNoFeatureAtLevel);

    public static AppException NoCompanion() => AppException.NotFound(Strings.CharCompanionNone);

    public async Task<CompanionOwner> OwnerAsync(Dnd5eCharacter character, CompanionGrant? grant, CancellationToken cancellationToken) =>
        new(character, await services.GetRequiredService<ICharacterSheetService>().CalculateAsync(character, cancellationToken), grant)
        {
            ClassName = grant is not null && await catalog.GetClassAsync(grant.ClassIndex, cancellationToken) is { } definition
                ? SheetCatalog.NameOf(definition, await services.GetRequiredService<IContentTextSource>().GetAsync(cancellationToken))
                : null,
        };

    public async Task<CompanionGrant?> GrantAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var classes = character.Classes.Select(c => c.ClassIndex).Distinct(StringComparer.Ordinal).ToList();
        var subclasses = character.Classes.Select(c => c.SubclassIndex).OfType<string>().Distinct(StringComparer.Ordinal).ToList();
        var features = await catalog.ListFeatureEffectsAsync(classes, subclasses, cancellationToken);
        return CompanionGrants.Find(character, features);
    }

    public async Task<CreatureDto> RequireBeastAsync(CompanionRule rule, string beastIndex, CancellationToken cancellationToken)
    {
        var index = beastIndex.Trim();
        var beast = await BeastAsync(index, cancellationToken);
        var inScope = beast is not null && (await beasts.ListAsync(cancellationToken)).Any(b => b.Index == (beast.SameAs ?? beast.Index));
        var closedList = rule.Creatures.Indexes.Count > 0;
        if (beast is null || !inScope || (!closedList && beast.CompanionOnly))
        {
            throw AppException.Validation("beastIndex", string.Format(Strings.CharCompanionCreatureUnknown, Strings.CharWordCreature, index));
        }

        if (!rule.AllowsCreature(beast.Index, beast.Type, beast.ChallengeRating, beast.Size))
        {
            throw AppException.Validation(
                "beastIndex",
                closedList
                    ? string.Format(Strings.CharCompanionNotInList, beast.Name)
                    : string.Format(Strings.CharCompanionNotMatchingFilter, beast.Name, DescribeFilter(rule.Creatures.Filter ?? new CompanionCreatureFilter())));
        }

        return beast;
    }

    public static CompanionStatBlock Calculate(CreatureDto beast, CharacterCompanion companion, CompanionOwner owner)
    {
        var grant = owner.Grant;
        var roll = new CompanionHitDiceRoll(owner.Roll, companion.HitDiceRolled, companion.HitDiceCount);
        return CompanionCalculator.Calculate(
            grant?.Rule ?? NoFeature,
            owner.For(ToDomain(beast), companion.Ability, companion.AbilityBonuses),
            owner.ClassName ?? grant?.ClassIndex ?? string.Empty,
            roll,
            companion.HitPointsMaxOverride);
    }

    public async Task<int> MaxHitPointsAsync(CharacterCompanion companion, CompanionOwner owner, CancellationToken cancellationToken) =>
        await BeastAsync(companion.BeastIndex, cancellationToken) is { } beast
            ? Calculate(beast, companion, owner).HitPointsMax.Total
            : companion.HitPointsMaxOverride ?? companion.HitPointsCurrent;

    public Task<CreatureDto?> BeastAsync(string index, CancellationToken cancellationToken) =>
        beasts.FindAsync(index.Trim().ToLowerInvariant(), cancellationToken);

    private static string DescribeFilter(CompanionCreatureFilter filter)
    {
        var cr = string.Format(Strings.CharCompanionFilterCr, CreatureDto.FormatChallengeRating(filter.MaxChallengeRating));
        var parts = new List<string> { string.Format(Strings.CharCompanionFilterTypes, string.Join(Strings.CharCompanionFilterOr, filter.Types)), cr };
        var text = string.Join(", ", parts);
        return filter.Sizes.Count == 0 ? text : string.Format(Strings.CharCompanionFilterCrAndSize, text, string.Join(Strings.CharCompanionFilterOr, filter.Sizes));
    }
}
