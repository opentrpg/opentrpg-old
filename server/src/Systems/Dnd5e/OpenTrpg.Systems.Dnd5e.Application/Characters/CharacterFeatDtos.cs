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

public sealed record CharacterFeatDto(
    string Index,
    string Name,
    IReadOnlyList<string> Description,
    string? PrerequisitesText,
    string? Ability,
    int Level,
    string? ClassIndex) : IConditionedElement
{
    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }

    public ElementUsesDto? Uses { get; init; }

    public string? Language { get; init; }

    public static CharacterFeatDto From(CharacterChoice choice, OptionDefinition? definition, ContentTexts texts)
    {
        var feat = choice.Selection.Feat!;
        var t = texts.For(definition?.Source, definition?.LocalizedJson);
        return new CharacterFeatDto(
            feat.Index,
            definition is null ? feat.Name : t.Text("name", definition.Name),
            definition is null ? [] : t.Paragraphs("description", definition.Description),
            definition is null ? null : t.NullableText("prerequisitesText", definition.PrerequisitesText),
            choice.Selection.Ability,
            choice.Level,
            choice.ClassIndex)
        {
            Trigger = ElementConditions.Trigger(definition is null ? null : t.NullableText("trigger", definition.Trigger)),
            Language = definition is null ? null : t.Language,
        };
    }
}

public sealed record CharacterFeatureDto(
    string Index,
    string Name,
    string ClassIndex,
    string ClassName,
    string? SubclassIndex,
    string? SubclassName,
    int Level,
    string Source) : IConditionedElement
{
    public IReadOnlyList<RequirementDto> Requirements { get; init; } = [];

    public string? Trigger { get; init; }

    public ElementUsesDto? Uses { get; init; }

    public string Language { get; init; } = LocalizedText.DefaultLanguage;
}

public sealed record ChoiceItemDto(string Index, string Name)
{
    public static ChoiceItemDto From(ChoiceItem item) => new(item.Index, item.Name);
}

public sealed record CharacterChoiceDto(
    Guid Id,
    int Level,
    string? ClassIndex,
    string Key,
    string Name,
    string Kind,
    IReadOnlyList<ChoiceItemDto> Selected,
    IReadOnlyList<ChoiceItemDto> Replaced,
    IReadOnlyDictionary<string, int>? Asi,
    ChoiceItemDto? Feat,
    string? Ability,
    DateTimeOffset CreatedAt)
{
    public static CharacterChoiceDto From(CharacterChoice choice, string name, Func<ChoiceItem, string> nameOf)
    {
        ArgumentNullException.ThrowIfNull(choice);
        ArgumentNullException.ThrowIfNull(nameOf);
        ChoiceItemDto Item(ChoiceItem item) => new(item.Index, nameOf(item));
        var selection = choice.Selection;
        return new CharacterChoiceDto(
            choice.Id,
            choice.Level,
            choice.ClassIndex,
            choice.Key,
            name,
            selection.Kind,
            selection.Selected.Select(Item).ToList(),
            selection.Replaced.Select(Item).ToList(),
            selection.Asi,
            selection.Feat is null ? null : Item(selection.Feat),
            selection.Ability,
            choice.CreatedAt);
    }
}
