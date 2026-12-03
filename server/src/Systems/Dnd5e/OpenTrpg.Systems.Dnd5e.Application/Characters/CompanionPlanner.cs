using System.Globalization;
using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CompanionPlanner(ICatalogRepository catalog, ICreatureCatalog beasts, ICharacterCompanionRepository companions, IServiceProvider services)
{
    private static readonly CompanionRule NoFeature = new(CompanionRule.MaxChallengeRatingLimit, [], null, false, false);

    public static AppException NoCompanionFeature() =>
        AppException.Conflict(Strings.CharCompanionNoFeatureAtLevel);

    public static AppException NoCompanion() => AppException.NotFound(Strings.CharCompanionNone);

    public async Task<CompanionContext> ContextAsync(Dnd5eCharacter character, CompanionGrant? grant, CancellationToken cancellationToken)
    {
        if (grant?.Rule.HitPointsTerms?.Any(t => t.Symbol.StartsWith("mod:", StringComparison.Ordinal)) != true)
        {
            return new CompanionContext(character.TotalLevel, _ => 0);
        }

        var sheet = await services.GetRequiredService<ICharacterSheetService>().CalculateAsync(character, cancellationToken);
        return Context(character, sheet);
    }

    public static CompanionContext Context(Dnd5eCharacter character, CharacterSheet sheet)
    {
        var modifiers = sheet.AbilityModifiers;
        return new CompanionContext(character.TotalLevel, a => modifiers.GetValueOrDefault(a));
    }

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
        if (beast is null || !inScope || (rule.CreatureIndexes.Count == 0 && (!beast.IsBeast || beast.CompanionOnly)))
        {
            throw AppException.Validation("beastIndex", string.Format(Strings.CharCompanionCreatureUnknown, (rule.CreatureIndexes.Count == 0 ? Strings.CharWordBeast : Strings.CharWordCreature), index));
        }

        if (!rule.AllowsCreature(beast.Index, beast.IsBeast, beast.ChallengeRating, beast.Size))
        {
            throw AppException.Validation(
                "beastIndex",
                rule.CreatureIndexes.Count > 0
                    ? string.Format(Strings.CharCompanionNotInList, beast.Name)
                    : string.Format(Strings.CharCompanionNotMatchingFilter, beast.Name, DescribeFilter(rule)));
        }

        return beast;
    }

    public static int MaxHitPoints(CreatureDto beast, CompanionGrant? grant, int? maxOverride = null, CompanionContext? context = null) =>
        CompanionCalculator.Calculate(ToDomain(beast), grant?.Rule ?? NoFeature, grant?.ClassIndex ?? string.Empty, grant?.ClassLevel ?? 0, 0, maxOverride, context)
            .HitPointsMax.Total;

    public async Task<int> MaxHitPointsAsync(CharacterCompanion companion, CompanionGrant? grant, CompanionContext? context, CancellationToken cancellationToken) =>
        await BeastAsync(companion.BeastIndex, cancellationToken) is { } beast
            ? MaxHitPoints(beast, grant, companion.HitPointsMaxOverride, context)
            : companion.HitPointsMaxOverride ?? companion.HitPointsCurrent;
}
