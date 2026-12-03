using OpenTrpg.Core.Domain.Catalog;
using System.Globalization;
using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record BeastSummaryDto(
    string Index,
    string Name,
    string Size,
    double ChallengeRating,
    string ChallengeRatingText,
    int ArmorClass,
    int HitPoints,
    IReadOnlyDictionary<string, SpeedDto> Speeds)
{
    public CatalogProvenance? Provenance { get; init; }

    public string Type { get; init; } = BeastDto.BeastType;

    public string Source { get; init; } = "srd";
}

public sealed record BeastDamageDto(string Dice, string? Type);

public sealed record BeastSaveDto(int Dc, string Ability);

public sealed record BeastTraitDto(string Name, string Description, BeastSaveDto? Save);

public sealed record BeastActionDto(
    string Name,
    string Description,
    int? AttackBonus,
    IReadOnlyList<BeastDamageDto> Damage,
    BeastSaveDto? Save,
    bool IsMultiattack);

public sealed record BeastDto(
    string Index,
    string Name,
    string Size,
    string Alignment,
    double ChallengeRating,
    string ChallengeRatingText,
    int Xp,
    int ProficiencyBonus,
    int ArmorClass,
    string? ArmorClassType,
    int HitPoints,
    string HitDice,
    string? HitPointsRoll,
    IReadOnlyDictionary<string, SpeedDto> Speeds,
    IReadOnlyDictionary<string, int> Abilities,
    IReadOnlyDictionary<string, int> SavingThrows,
    IReadOnlyDictionary<string, int> Skills,
    IReadOnlyDictionary<string, string> Senses,
    int PassivePerception,
    string Languages,
    IReadOnlyList<string> DamageVulnerabilities,
    IReadOnlyList<string> DamageResistances,
    IReadOnlyList<string> DamageImmunities,
    IReadOnlyList<string> ConditionImmunities,
    IReadOnlyList<BeastTraitDto> Traits,
    IReadOnlyList<BeastActionDto> Actions,
    string? Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public const string BeastType = "beast";

    public string Type { get; init; } = BeastType;

    public string? Subtype { get; init; }

    public IReadOnlyList<BeastActionDto> Reactions { get; init; } = [];

    public IReadOnlyList<BeastActionDto> LegendaryActions { get; init; } = [];

    public string Source { get; init; } = "srd";

    public bool IsBeast => string.Equals(Type, BeastType, StringComparison.OrdinalIgnoreCase);

    public BeastSummaryDto ToSummary() =>
        new(Index, Name, Size, ChallengeRating, ChallengeRatingText, ArmorClass, HitPoints, Speeds) { Type = Type, Source = Source, Provenance = Provenance };

    public static string FormatChallengeRating(double cr) => cr switch
    {
        0.125 => "1/8",
        0.25 => "1/4",
        0.5 => "1/2",
        _ => cr.ToString("0.###", CultureInfo.InvariantCulture),
    };
}

public interface IBeastCatalog
{
    Task<IReadOnlyList<BeastDto>> ListAsync(CancellationToken cancellationToken = default);

    Task<BeastDto?> FindAsync(string index, CancellationToken cancellationToken = default);
}

public sealed record SearchBeastsQuery(double? MaxCr, bool? Fly, bool? Swim, string? Q, string? Type = null);

public sealed class SearchBeastsQueryValidator : AbstractValidator<SearchBeastsQuery>
{
    public SearchBeastsQueryValidator()
    {
        RuleFor(x => x.MaxCr).InclusiveBetween(0, 30).WithMessage(_ => Strings.CatalogMaxCrRange);
        RuleFor(x => x.Q).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.CatalogSearchTooLong);
    }
}

public sealed class SearchBeastsHandler(IBeastCatalog beasts)
{
    public async Task<IReadOnlyList<BeastSummaryDto>> HandleAsync(SearchBeastsQuery query, CancellationToken cancellationToken = default)
    {
        var search = CatalogQueryDefaults.NormalizeSearch(query.Q);
        var type = string.IsNullOrWhiteSpace(query.Type) ? null : query.Type.Trim();
        return (await beasts.ListAsync(cancellationToken))
            .Where(b => type is null || string.Equals(b.Type, type, StringComparison.OrdinalIgnoreCase))
            .Where(b => query.MaxCr is not { } max || b.ChallengeRating <= max)
            .Where(b => query.Fly is not { } fly || HasSpeed(b, "fly") == fly)
            .Where(b => query.Swim is not { } swim || HasSpeed(b, "swim") == swim)
            .Where(b => search is null || b.Name.Contains(search, StringComparison.OrdinalIgnoreCase))
            .OrderBy(b => b.ChallengeRating)
            .ThenBy(b => b.Name, StringComparer.OrdinalIgnoreCase)
            .Select(b => b.ToSummary())
            .ToList();
    }

    private static bool HasSpeed(BeastDto beast, string kind) => SpeedDto.Of(beast.Speeds, kind) > 0;
}

public sealed class GetBeastHandler(IBeastCatalog beasts)
{
    public async Task<BeastDto> HandleAsync(string index, CancellationToken cancellationToken = default) =>
        await beasts.FindAsync(index.Trim().ToLowerInvariant(), cancellationToken) ?? throw CatalogErrors.BeastNotFound();
}
