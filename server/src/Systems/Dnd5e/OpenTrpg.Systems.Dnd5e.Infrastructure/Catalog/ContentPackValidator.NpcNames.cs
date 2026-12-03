using OpenTrpg.Systems.Dnd5e.Domain.Rules;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private void NpcNames(string path, PackNpcNamesJson table, ContentPackRows rows)
    {
        var index = Index($"{path}.index", "npcNames", table.Index);
        var races = new List<string>();
        ForEach($"{path}.races", table.Races, (racePath, race) =>
        {
            if (Reference(racePath, race) is { } reference)
            {
                races.Add(reference);
            }
        });
        var starts = Syllables($"{path}.starts", table.Starts, required: true, allowEmpty: false);
        var middles = Syllables($"{path}.middles", table.Middles, required: false, allowEmpty: true);
        var ends = Syllables($"{path}.ends", table.Ends, required: true, allowEmpty: false);
        var families = Syllables($"{path}.families", table.Families, required: false, allowEmpty: false);
        if (index is not null)
        {
            rows.NpcNames.Add(new NpcNameTable
            {
                Index = index,
                Races = races,
                Starts = starts,
                Middles = middles.Count == 0 ? [string.Empty] : middles,
                Ends = ends,
                Families = families,
                ProvenanceJson = Provenance(path, table.Provenance),
                Source = _id,
            });
        }
    }

    private List<string> Syllables(string path, List<string?>? values, bool required, bool allowEmpty)
    {
        if (values is not { Count: > 0 })
        {
            if (required)
            {
                AddError(path, Strings.PackRequiredField);
            }

            return [];
        }

        if (values.Count > NpcNameTable.MaxEntries)
        {
            AddError(path, string.Format(Strings.PackMaxEntries, NpcNameTable.MaxEntries));
            return [];
        }

        var result = new List<string>();
        for (var i = 0; i < values.Count; i++)
        {
            var text = values[i]?.Trim();
            if (text is null || (text.Length == 0 && !allowEmpty) || text.Length > NpcNameTable.EntryMaxLength)
            {
                AddError($"{path}[{i}]", string.Format(Strings.PackMaxCharacters, NpcNameTable.EntryMaxLength));
                continue;
            }

            result.Add(text);
        }

        return result;
    }
}
