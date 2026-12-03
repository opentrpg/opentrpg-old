using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Index, int Level)> _expandedSpellReferences = [];

    private string? ExpandedSpellList(string path, List<PackExpandedSpellJson?> list)
    {
        var spells = new List<ExpandedSpell>();
        var tags = new List<string>();
        var seen = new HashSet<string>(StringComparer.Ordinal);
        ForEach(path, list, (spellPath, spell) =>
        {
            if (spell.Tags is not null)
            {
                if (spell.Index is not null || spell.Level is not null)
                {
                    AddError(spellPath, Strings.PackIndexLevelOrTags);
                    return;
                }

                foreach (var tag in SpellTagList($"{spellPath}.tags", spell.Tags).Where(t => !tags.Contains(t)))
                {
                    tags.Add(tag);
                }

                return;
            }

            var index = Reference($"{spellPath}.index", spell.Index);
            var level = RequiredInt($"{spellPath}.level", spell.Level, 0, 9);
            if (index is null)
            {
                if (string.IsNullOrWhiteSpace(spell.Index))
                {
                    AddError($"{spellPath}.index", Strings.PackRequiredField);
                }

                return;
            }

            if (!seen.Add(index))
            {
                AddError($"{spellPath}.index", string.Format(Strings.PackExpandedSpellDuplicate, index));
                return;
            }

            if (level is { } l)
            {
                _expandedSpellReferences.Add((spellPath, index, l));
                spells.Add(new ExpandedSpell(index, l));
            }
        });

        return ExpandedSpell.ToJson(spells, tags);
    }

    private void CheckExpandedSpellReferences(ContentPackRows rows)
    {
        if (_expandedSpellReferences.Count == 0)
        {
            return;
        }

        var levels = new Dictionary<string, int>(StringComparer.Ordinal);
        foreach (var (index, source) in _context.Spells ?? new Dictionary<string, string>())
        {
            if (IsOtherSource(source) && _context.SpellLevels?.TryGetValue(index, out var level) == true)
            {
                levels[index] = level;
            }
        }

        foreach (var spell in rows.Spells)
        {
            levels[spell.Index] = spell.Level;
        }

        foreach (var (path, index, level) in _expandedSpellReferences)
        {
            if (!levels.TryGetValue(index, out var actual))
            {
                AddError($"{path}.index", string.Format(Strings.PackSpellNotInCatalogOrPack, index));
            }
            else if (actual != level)
            {
                AddError($"{path}.level", string.Format(Strings.PackSpellLevelMismatch, index, actual, level));
            }
        }
    }
}
