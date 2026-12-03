using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial record PlannedChoice
{
    public LevelUpChoiceDto ToDto(ContentTexts? texts = null)
    {
        var resolved = texts ?? ContentTexts.Originals;
        var rule = resolved.For(Rule.Source, Rule.LocalizedJson);
        return new LevelUpChoiceDto(
            Rule.Key,
            rule.Text("name", Rule.Name),
            Rule.Kind.ToString(),
            Rule.Choose,
            Required,
            Replace is { } replace ? new ChoiceReplaceDto(replace.Policy, replace.Levels, replace.Rest, replace.Count) : null,
            Rule.Cumulative,
            Note.Length == 0 ? Note : rule.Text("note", Note),
            Rule.SubclassIndex,
            Rule.SetId,
            FreeText,
            [.. Options.Select(o => OptionDto(o, resolved))],
            [.. Known.Select(ChoiceItemDto.From)],
            Warning)
        {
            AlsoFrom = Rule.AlsoFrom,
            Requires = Requires,
            Fixed = [.. Fixed.Select(ChoiceItemDto.From)],
            Label = Rule.Label is { } label ? rule.Text("label", label) : null,
            LinkedTo = LinkedTo,
        };
    }

    private static LevelUpOptionDto OptionDto(PlannedOption o, ContentTexts texts)
    {
        var t = o.Definition is { } definition ? texts.For(definition.Source, definition.LocalizedJson) : ContentTexts.Originals.For(null, (string?)null);
        var name = t.Named("name", o.Name);
        return new LevelUpOptionDto(
            o.Index,
            name.Name,
            t.Paragraphs("description", o.Description),
            o.PrerequisitesText is { } prerequisites ? t.Text("prerequisitesText", prerequisites) : null,
            o.Eligible,
            o.Reason,
            o.SpellLevel,
            o.Preview,
            o.Definition?.AbilityIncrease is { } increase ? new AbilityIncreaseDto(increase.Amount, increase.From) : null,
            o.SpellCategory)
        {
            OriginalName = name.OriginalName,
            Cost = o.Cost,
            Requires = o.Requires,
            ItemId = o.ItemId,
            Requirements = o.Requirements,
            Trigger = o.Trigger,
            SetId = o.Definition?.SetId,
            Parent = o.Definition?.Parent,
            RemoveSavingThrows = o.Definition?.Grants.RemoveSavingThrows is { } remove ? new RemoveSavingThrowsDto(remove.Choose, remove.From) : null,
        };
    }
}
