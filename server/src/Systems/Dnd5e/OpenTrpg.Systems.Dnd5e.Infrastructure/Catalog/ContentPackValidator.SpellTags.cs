using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly HashSet<string> _packSpellTags = new(StringComparer.Ordinal);

    private readonly List<(string Path, string Index)> _taggedSpellReferences = [];

    private bool KnownSpellTag(string tag) =>
        _packSpellTags.Contains(tag)
        || (_context.Vocabularies?.TryGetValue(ReferenceEntry.SpellTags, out var known) == true && known.Contains(tag));

    private List<string> SpellTagList(string path, List<string?>? tags, int max = SpellTag.MaxTagsPerSpell)
    {
        var result = new List<string>();
        if (tags is { Count: > 0 } && tags.Count > max)
        {
            AddError(path, string.Format(Strings.PackMaxTags, max));
            return result;
        }

        ForEachText(path, tags, (tagPath, value) =>
        {
            var tag = value.ToLowerInvariant();
            if (!KnownSpellTag(tag))
            {
                AddError(tagPath, string.Format(Strings.PackSpellTagUnknown, value));
            }
            else if (!result.Contains(tag))
            {
                result.Add(tag);
            }
        });
        return result;
    }

    private void TaggedSpells(string path, string tag, List<string?>? spells, ContentPackRows rows)
    {
        ForEachText(path, spells, (spellPath, value) =>
        {
            if (Reference(spellPath, value) is { } spellIndex && !rows.SpellTags.Any(t => t.Tag == tag && t.SpellIndex == spellIndex))
            {
                _taggedSpellReferences.Add((spellPath, spellIndex));
                rows.SpellTags.Add(new SpellTag { Tag = tag, SpellIndex = spellIndex, Source = _id });
            }
        });
    }

    private void CheckTaggedSpellReferences(ContentPackRows rows)
    {
        foreach (var (path, index) in _taggedSpellReferences)
        {
            var exists = rows.Spells.Any(s => s.Index == index)
                || (_context.Spells?.TryGetValue(index, out var source) == true && IsOtherSource(source));
            if (!exists)
            {
                AddError(path, string.Format(Strings.PackSpellNotFoundInSrdPacks, index));
            }
        }
    }
}
