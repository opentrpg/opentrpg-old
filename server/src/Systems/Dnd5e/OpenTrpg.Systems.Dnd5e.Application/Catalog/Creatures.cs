using OpenTrpg.Core.Domain.Catalog;
using System.Globalization;
using System.Text.Json.Nodes;
using System.Text.Json.Serialization;
using FluentValidation;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed record CreatureSummaryDto(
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

    public string Type { get; init; } = CreatureDto.BeastType;

    public string Source { get; init; } = "srd";

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }
}

public sealed record CreatureDamageDto(string Dice, string? Type);

public sealed record CreatureSaveDto(int Dc, string Ability);

public sealed record CreatureRechargeRollDto(string Dice, int Min);

public sealed record CreatureUsageDto(int? Max, string? Recharge, CreatureRechargeRollDto? RechargeRoll);

public sealed record CreatureTraitDto(string Name, string Description, CreatureSaveDto? Save)
{
    public CreatureUsageDto? Usage { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public JsonObject? Localized { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? OriginalName { get; init; }
}

public sealed record CreatureActionDto(
    string Name,
    string Description,
    int? AttackBonus,
    IReadOnlyList<CreatureDamageDto> Damage,
    CreatureSaveDto? Save,
    bool IsMultiattack)
{
    public CreatureUsageDto? Usage { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public JsonObject? Localized { get; init; }

    [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
    public string? OriginalName { get; init; }
}

public sealed record CreatureDto(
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
    IReadOnlyList<CreatureTraitDto> Traits,
    IReadOnlyList<CreatureActionDto> Actions,
    string? Description)
{
    public CatalogProvenance? Provenance { get; init; }

    public const string BeastType = "beast";

    public string Type { get; init; } = BeastType;

    public string? Subtype { get; init; }

    public IReadOnlyList<CreatureActionDto> Reactions { get; init; } = [];

    public IReadOnlyList<CreatureActionDto> LegendaryActions { get; init; } = [];

    public bool CompanionOnly { get; init; }

    public string? SameAs { get; init; }

    public string Source { get; init; } = "srd";

    public string Language { get; init; } = LocalizedText.DefaultLanguage;

    public IReadOnlyDictionary<string, object?>? Original { get; init; }

    public bool IsBeast => string.Equals(Type, BeastType, StringComparison.OrdinalIgnoreCase);

    public CreatureSummaryDto ToSummary() =>
        new(Index, Name, Size, ChallengeRating, ChallengeRatingText, ArmorClass, HitPoints, Speeds)
        {
            Type = Type, Source = Source, Provenance = Provenance, Language = Language, Original = Original,
        };

    public static string FormatChallengeRating(double cr) => cr switch
    {
        0.125 => "1/8",
        0.25 => "1/4",
        0.5 => "1/2",
        _ => cr.ToString("0.###", CultureInfo.InvariantCulture),
    };
}

public interface ICreatureCatalog
{
    Task<IReadOnlyList<CreatureDto>> ListAsync(CancellationToken cancellationToken = default);

    Task<IReadOnlyList<CreatureDto>> ListMatchingAsync(string? search, CancellationToken cancellationToken = default);

    Task<CreatureDto?> FindAsync(string index, CancellationToken cancellationToken = default);
}

public sealed record SearchCreaturesQuery(double? MaxCr, bool? Fly, bool? Swim, string? Q, string? Type = null, bool? CompanionOnly = null);

public sealed class SearchCreaturesQueryValidator : AbstractValidator<SearchCreaturesQuery>
{
    public SearchCreaturesQueryValidator()
    {
        RuleFor(x => x.MaxCr).InclusiveBetween(0, 30).WithMessage(_ => Strings.CatalogMaxCrRange);
        RuleFor(x => x.Q).MaximumLength(CatalogQueryDefaults.SearchMaxLength).WithMessage(_ => Strings.CatalogSearchTooLong);
    }
}

public sealed class SearchCreaturesHandler(ICreatureCatalog creatures)
{
    public async Task<IReadOnlyList<CreatureSummaryDto>> HandleAsync(SearchCreaturesQuery query, CancellationToken cancellationToken = default)
    {
        var search = CatalogQueryDefaults.SearchTerm(query.Q);
        var type = string.IsNullOrWhiteSpace(query.Type) ? null : query.Type.Trim();
        var companionOnly = query.CompanionOnly ?? false;
        return (await creatures.ListMatchingAsync(search, cancellationToken))
            .Where(b => b.CompanionOnly == companionOnly)
            .Where(b => type is null || string.Equals(b.Type, type, StringComparison.OrdinalIgnoreCase))
            .Where(b => query.MaxCr is not { } max || b.ChallengeRating <= max)
            .Where(b => query.Fly is not { } fly || HasSpeed(b, "fly") == fly)
            .Where(b => query.Swim is not { } swim || HasSpeed(b, "swim") == swim)
            .OrderBy(b => b.ChallengeRating)
            .ThenBy(b => b.Name, StringComparer.OrdinalIgnoreCase)
            .Select(b => b.ToSummary())
            .ToList();
    }

    private static bool HasSpeed(CreatureDto creature, string kind) => SpeedDto.Of(creature.Speeds, kind) > 0;
}

public sealed class GetCreatureHandler(ICreatureCatalog creatures)
{
    public async Task<CreatureDto> HandleAsync(string index, CancellationToken cancellationToken = default) =>
        await creatures.FindAsync(index.Trim().ToLowerInvariant(), cancellationToken) ?? throw CatalogErrors.CreatureNotFound();
}
