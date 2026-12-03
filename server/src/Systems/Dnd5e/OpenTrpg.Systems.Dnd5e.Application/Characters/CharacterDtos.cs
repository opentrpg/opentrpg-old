using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Items;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record CharacterClassSummaryDto(string ClassIndex, string ClassName, string? SubclassName, int Level);

public sealed record Dnd5eRosterLineDto(
    string? RaceName,
    IReadOnlyList<CharacterClassSummaryDto> Classes,
    int Level,
    int? HitPointsCurrent,
    int? HitPointsMax);

public sealed record CharacterClassDto(string ClassIndex, string ClassName, string? SubclassIndex, string? SubclassName, int Level, int Order, bool CatalogMissing = false);

public sealed record CharacterProficiencyDto(Guid Id, string Type, string Key, bool Expertise, string Source);

public sealed record CharacterSpellDto(Guid Id, string SpellIndex, string ClassIndex, bool IsPrepared, bool AlwaysPrepared, string? SpellName, int? SpellLevel, bool CatalogMissing = false, string? Category = null)
    : IConditionedElement
{
    public bool Concentration { get; init; }

    public bool Ritual { get; init; }

    public bool AtWill { get; init; }

    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }

    public ElementUsesDto? Uses => null;
}

public sealed record CharacterOverrideDto(string Field, int Value, string? Note);

public sealed record CharacterResourceDto(Guid Id, string? Key, string Name, int Max, int Used, string Recharge, bool IsAuto)
{
    public RollOnRestDto? RollOnRest { get; init; }

    public IReadOnlyList<int> Rolls { get; init; } = [];

    public bool RollsPending { get; init; }

    public string? Dice { get; init; }

    public string? Source { get; init; }

    public ValueBreakdownDto? Breakdown { get; init; }

    public IReadOnlyList<CharacterOptionCostDto> Options { get; init; } = [];

    public RechargeRollDto? RechargeRoll { get; init; }

    public string? SourceKind { get; init; }

    public string? SourceIndex { get; init; }

    public string? SourceDescription { get; init; }

    public string? RechargeText { get; init; }

    public string Timing { get; init; } = nameof(ResourceTiming.Any);

    public IReadOnlyList<string> Allows { get; init; } = [];

    public DiceBreakdownDto? DiceBreakdown { get; init; }

    public string? Regain { get; init; }

    public ResourceSpendDto? Spend { get; init; }

    public bool PlayerRestore { get; init; }

    public string? OriginalName { get; init; }

    public string? Language { get; init; }

    public static CharacterResourceDto From(CharacterResource r, ResourceTemplate? template = null, ContentTexts? texts = null)
    {
        var t = (texts ?? ContentTexts.Originals).For(template?.TextSource, template?.Localized);
        var name = template?.Localized is null ? new ResolvedName(r.Name, null) : t.Named("name", r.Name);
        return Of(r, template) with
        {
            Name = name.Name,
            OriginalName = name.OriginalName,
            Language = template is null ? null : t.Language,
            RechargeText = template?.RechargeText is { } text ? t.Text("rechargeText", text) : null,
        };
    }

    private static CharacterResourceDto Of(CharacterResource r, ResourceTemplate? template) => new(r.Id, r.Key, r.Name, r.Max, r.Used, r.Recharge.ToString(), r.IsAuto)
    {
        RollOnRest = r.RollOnRest is { } roll ? new RollOnRestDto(roll.Dice, roll.Count, roll.Rest == RestKind.Short ? "short" : "long") : null,
        Rolls = r.Rolls,
        RollsPending = r.RollsPending,
        Dice = template?.Dice,
        Source = template?.Source,
        Breakdown = template?.Breakdown is { } breakdown && breakdown.Total == r.Max ? ValueBreakdownDto.From(breakdown) : null,
        RechargeRoll = template?.RechargeRoll is { } recharge ? new RechargeRollDto(recharge.Dice, recharge.Min) : null,
        SourceKind = template?.SourceKind,
        SourceIndex = template?.SourceIndex,
        SourceDescription = template?.SourceDescription,
        RechargeText = template?.RechargeText,
        Timing = (template?.Timing ?? ResourceTiming.Any).ToString(),
        Allows = template?.Allows.Select(a => a.ToString()).ToList() ?? [],
        DiceBreakdown = template?.DiceBreakdown is { } dice ? new DiceBreakdownDto(dice.Text, [.. dice.Parts.Select(p => new DicePartDto(p.Label, p.Text))]) : null,
        Regain = r.Regain,
        Spend = template?.Spend is { } spend ? new ResourceSpendDto(spend.Max, spend.OnMiss.ToString()) : null,
        PlayerRestore = template?.PlayerRestore ?? false,
    };
}

public sealed record DiceBreakdownDto(string Text, IReadOnlyList<DicePartDto> Parts);

public sealed record DicePartDto(string Label, string Text);

public sealed record ResourceSpendDto(int Max, string OnMiss);

public sealed record RechargeRollDto(string Dice, int Min);

public sealed record RollOnRestDto(string Dice, int Count, string Rest);

public sealed record SpellSlotDto(int Level, int Max, int Used);

public sealed record CharacterConditionDto(string Index, string? Note);

public sealed record AbilityDto(int Score, int Modifier, bool Overridden);

public sealed record SavingThrowDto(int Value, bool Proficient, bool Overridden);

public sealed record SheetSkillDto(string Index, string Name, string Ability, int Value, bool Proficient, bool Expertise, bool Overridden);

public sealed record HitDiceDto(string ClassIndex, int Die, int Total, int Remaining);

public sealed record SpellcastingDto(string ClassIndex, string Ability, int SaveDc, int AttackBonus, int? PreparedMax)
{
    public string? Name { get; init; }

    public bool AbilityOverridden { get; init; }

    public int? SpellsKnownMax { get; init; }

    public int? CantripsKnownMax { get; init; }

    public int MaxSpellLevel { get; init; }

    public string? Progression { get; init; }

    public IReadOnlyList<int> HitPointCost { get; init; } = [];

    public string? UsesResource { get; init; }

    public int? CantripSaveDc { get; init; }

    public int? CantripAttackBonus { get; init; }

    public int CriticalRange { get; init; } = 20;

    public string? CriticalRangeSource { get; init; }

    public int? SaveAutoFail { get; init; }

    public string? SaveAutoFailSource { get; init; }
}
