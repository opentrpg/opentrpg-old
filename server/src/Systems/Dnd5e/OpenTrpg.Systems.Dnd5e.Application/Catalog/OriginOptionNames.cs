using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public static class OriginOptionNames
{
    public const string Skill = "skill";

    public const string Tool = "tool";

    public const string Spell = "spell";

    public static async Task<Func<string, OriginOption, string>> LoadAsync(
        ICatalogRepository catalog,
        IEnumerable<RaceChoices> choices,
        ContentTexts texts,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(catalog);
        ArgumentNullException.ThrowIfNull(texts);
        var all = choices.Where(c => !c.IsEmpty).ToList();
        var names = new Dictionary<(string, string), string>();
        if (all.Any(c => c.Skills.Count > 0))
        {
            foreach (var skill in await catalog.ListSkillsAsync(cancellationToken))
            {
                names[(Skill, skill.Index)] = texts.Name(Dnd5eCatalogSources.Srd, skill.LocalizedJson, skill.Name);
            }
        }

        var tools = all.SelectMany(c => c.Tools).SelectMany(g => g.Fixed.Concat(g.From)).Select(o => o.Index).Distinct(StringComparer.Ordinal).ToList();
        foreach (var tool in tools.Count == 0 ? [] : await catalog.ListCatalogItemsByIndexAsync(tools, cancellationToken))
        {
            names[(Tool, tool.Index ?? string.Empty)] = texts.Name(tool.Source, tool.LocalizedJson, tool.Name);
        }

        var spells = all.SelectMany(c => c.Cantrip?.From ?? []).Select(o => o.Index).Distinct(StringComparer.Ordinal).ToList();
        foreach (var spell in spells.Count == 0 ? [] : await catalog.ListSpellsByIndexAsync(spells, cancellationToken))
        {
            names[(Spell, spell.Index)] = texts.Name(spell.Source, spell.LocalizedJson, spell.Name);
        }

        return (kind, option) => names.GetValueOrDefault((kind, option.Index)) ?? option.Name;
    }
}
