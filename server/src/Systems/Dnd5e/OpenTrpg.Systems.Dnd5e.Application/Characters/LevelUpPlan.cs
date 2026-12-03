using OpenTrpg.Core.Application.Requirements;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Items;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PlannedOption(
    string Index,
    string Name,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    bool Eligible,
    string? Reason,
    int? SpellLevel,
    OptionDefinition? Definition,
    IReadOnlyList<EffectPreviewDto> Preview,
    string? SpellCategory = null)
{
    public string? DamageType { get; init; }

    public OptionCostDto? Cost { get; init; }

    public OptionRequirementDto? Requires { get; init; }

    public string? ItemId { get; init; }

    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }

    public string? TextSource { get; init; }

    public string? LocalizedJson { get; init; }

    public TextResolution TextsIn(ContentTexts texts) =>
        Definition is { } definition ? texts.For(definition.Source, definition.LocalizedJson) : texts.For(TextSource, LocalizedJson);

    public IReadOnlyList<string> DescriptionIn(TextResolution texts) =>
        SpellLevel is null ? texts.Paragraphs("description", Description) : [.. texts.Paragraphs("description", Description).Take(1)];
}

public sealed partial record PlannedChoice(LevelChoiceRule Rule, int Required, bool FreeText, IReadOnlyList<PlannedOption> Options, IReadOnlyList<ChoiceItem> Known)
{
    public string Note { get; init; } = GeneratedChoiceNotes.Resolve(Rule);

    public OptionRequirementDto? Requires { get; init; }

    public ChoiceReplace? Replace { get; init; }

    public IReadOnlyList<ChoiceItem> Fixed { get; init; } = [];

    public IReadOnlyList<ChoiceItem> FixedPending { get; init; } = [];

    public LinkedChoiceDto? LinkedTo { get; init; }

    public bool IsSame => Rule.LinkedTo is { IsSame: true };

    public ContentTexts Texts { get; init; } = ContentTexts.Originals;

    public IReadOnlyDictionary<string, (string? Source, string? LocalizedJson)> ItemTexts { get; init; } =
        new Dictionary<string, (string?, string?)>(StringComparer.Ordinal);

    public ChoiceItemDto ItemDto(ChoiceItem item, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(item);
        ArgumentNullException.ThrowIfNull(texts);
        return Option(item.Index) is { } option ? new(item.Index, option.TextsIn(texts).Text("name", item.Name))
            : ItemTexts.TryGetValue(item.Index, out var t) ? new(item.Index, texts.Name(t.Source, t.LocalizedJson, item.Name))
            : ChoiceItemDto.From(item);
    }

    public string ShownName => Texts.For(Rule.Source, Rule.LocalizedJson).Text("name", Rule.Name);

    public string Shown(PlannedOption option)
    {
        ArgumentNullException.ThrowIfNull(option);
        return option.TextsIn(Texts).Text("name", option.Name);
    }

    public PlannedOption? Option(string index) => Options.FirstOrDefault(o => o.Index == index);

    public string? Warning =>
        Rule.Choose <= 0 || Required >= Rule.Choose || IsSame ? null
        : Required == 0 ? Strings.CharPlanNoOptionEligible
        : string.Format(Strings.CharPlanSomeOptionsEligible, Required, Rule.Choose);
}

public sealed record InitialClassPlan(ClassDefinition Class, CharacterSheet Sheet, IReadOnlyList<PlannedChoice> Choices);

public sealed class LevelUpPlan
{
    public required Dnd5eCharacter Character { get; init; }

    public required CharacterSheet Sheet { get; init; }

    public required ClassDefinition Class { get; init; }

    public required CharacterClassLevel? Entry { get; init; }

    public required int NewClassLevel { get; init; }

    public required IReadOnlyList<LevelUpClassDto> Classes { get; init; }

    public required IReadOnlyList<LevelUpFeatureDto> AutomaticFeatures { get; init; }

    public required IReadOnlyList<PlannedChoice> Choices { get; init; }

    public required LevelUpSpellcastingDto? Spellcasting { get; init; }

    public IReadOnlyList<PlannedReplacement> Replacements { get; init; } = [];

    public bool IsNew => Entry is null;

    public LevelUpClassDto SelectedClass => Classes.First(c => c.ClassIndex == Class.Index);

    public int ConModifier => Sheet.Modifier(Abilities.Con);

    public LevelUpPlanDto ToDto(ContentTexts? texts = null) => new(
        Character.Id,
        Character.TotalLevel,
        Character.TotalLevel + 1,
        Class.Index,
        NewClassLevel,
        Class.HitDie,
        ConModifier,
        Classes,
        Features(texts),
        Choices.Select(c => c.ToDto(texts)).ToList(),
        Spellcasting,
        Features(texts).Select(f => new LevelUpNewFeatureDto(f.Feature.Name, f.Feature.Description, f.SubclassIndex) { OriginalName = f.Feature.OriginalName }).ToList());

    private IReadOnlyList<LevelUpFeatureDto> Features(ContentTexts? texts) =>
        texts is null ? AutomaticFeatures : [.. AutomaticFeatures.Select(f => f with { Feature = f.Feature.In(texts) })];
}
