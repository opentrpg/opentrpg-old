using System.Text.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record OriginChoiceDto(
    string Key,
    string Name,
    string Kind,
    string Source,
    int Choose,
    int Required,
    int? Amount,
    bool FreeText,
    string Note,
    IReadOnlyList<LevelUpOptionDto> Options,
    IReadOnlyList<ChoiceItemDto> Selected,
    ChoiceItemDto? Feat,
    string? Ability)
{
    public IReadOnlyList<string> RemovedSavingThrows { get; init; } = [];

    public string? ClassIndex { get; init; }

    public int? Level { get; init; }

    public string? SetId { get; init; }

    public OptionRequirementDto? Requires { get; init; }

    public string? Warning { get; init; }

    public IReadOnlyList<ChoiceItemDto> Fixed { get; init; } = [];

    public string? Label { get; init; }

    public LinkedChoiceDto? LinkedTo { get; init; }
}

public sealed record OriginChoicesDto(Guid CharacterId, bool Complete, IReadOnlyList<OriginChoiceDto> Choices);

public sealed record SaveOriginChoicesRequest(IReadOnlyList<LevelUpChoiceAnswer>? Choices);

public sealed class SaveOriginChoicesRequestValidator : AbstractValidator<SaveOriginChoicesRequest>
{
    public SaveOriginChoicesRequestValidator()
    {
        RuleFor(x => x.Choices).NotNull().WithMessage(_ => Strings.CharOriginChoicesRequired);
        RuleFor(x => x.Choices!.Count).LessThanOrEqualTo(LevelUpRequestValidator.MaxChoices)
            .WithMessage(_ => string.Format(Strings.CharChoicesTooMany, LevelUpRequestValidator.MaxChoices))
            .When(x => x.Choices is not null)
            .OverridePropertyName("choices");
        RuleForEach(x => x.Choices).Must(c => c is not null && !string.IsNullOrWhiteSpace(c.Key))
            .WithMessage(_ => Strings.CharChoiceKeyRequired)
            .When(x => x.Choices is not null);
    }
}

public sealed record PlannedOriginChoice(
    string Key,
    string Name,
    string Kind,
    string Source,
    int Choose,
    int Required,
    int? Amount,
    bool FreeText,
    string Note,
    IReadOnlyList<PlannedOption> Options)
{
    public PlannedOption? Option(string index) => Options.FirstOrDefault(o => o.Index == index);

    public PlannedChoice? Class { get; init; }

    public string? ClassIndex { get; init; }

    public OptionRequirementDto? Requires { get; init; }

    public IReadOnlyList<ChoiceItem> Fixed { get; init; } = [];

    public string? Label { get; init; }

    public System.Text.Json.Nodes.JsonObject? LabelLocalized { get; init; }

    public System.Text.Json.Nodes.JsonObject? NameLocalized { get; init; }

    public ContentTexts Texts { get; init; } = ContentTexts.Originals;

    public string ShownName => NameLocalized is null ? Name : Texts.For(TextSource, NameLocalized).Text("name", Name);

    public string Shown(PlannedOption option)
    {
        ArgumentNullException.ThrowIfNull(option);
        return option.TextsIn(Texts).Text("name", option.Name);
    }

    public IReadOnlyDictionary<string, (string? Source, string? LocalizedJson)> FixedTexts { get; init; } = new Dictionary<string, (string?, string?)>();

    public ChoiceItemDto ItemDto(ChoiceItem item, ContentTexts texts)
    {
        ArgumentNullException.ThrowIfNull(item);
        return Class is { } planned ? planned.ItemDto(item, texts)
            : Option(item.Index) is { } option ? new(item.Index, option.TextsIn(texts).Text("name", item.Name))
            : new(item.Index, FixedName(item, texts));
    }

    public string FixedName(ChoiceItem item, ContentTexts texts) =>
        FixedTexts.TryGetValue(item.Index, out var t) ? texts.Name(t.Source, t.LocalizedJson, item.Name) : item.Name;

    public string? TextSource { get; init; }
}
