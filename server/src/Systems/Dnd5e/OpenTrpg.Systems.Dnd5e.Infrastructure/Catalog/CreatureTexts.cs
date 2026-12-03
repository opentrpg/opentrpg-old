using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class CreatureTexts
{
    public static IReadOnlyList<CreatureActionDto> Actions(IReadOnlyList<CreatureActionDto> actions, ContentTexts texts, string source) =>
        [.. actions.Select(a =>
        {
            var t = texts.For(source, a.Localized);
            return a with
            {
                Name = t.Text("name", a.Name),
                Description = t.Text("description", a.Description),
                OriginalName = t.Named("name", a.Name).OriginalName,
                Localized = null,
            };
        })];

    public static CreatureTraitDto Trait(CreatureTraitDto trait, ContentTexts texts, string source)
    {
        var t = texts.For(source, trait.Localized);
        return trait with
        {
            Name = t.Text("name", trait.Name),
            Description = t.Text("description", trait.Description),
            OriginalName = t.Named("name", trait.Name).OriginalName,
            Localized = null,
        };
    }
}
