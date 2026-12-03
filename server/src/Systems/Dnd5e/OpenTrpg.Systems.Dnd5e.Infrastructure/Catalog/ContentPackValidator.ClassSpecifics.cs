using System.Text.Json;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private Dictionary<string, int> AbilityScores(string path, JsonElement value)
    {
        var result = new Dictionary<string, int>(StringComparer.Ordinal);
        if (value.ValueKind != JsonValueKind.Object)
        {
            AddError(path, Strings.PackMinimumScoresObject);
            return result;
        }

        foreach (var property in value.EnumerateObject())
        {
            var ability = property.Name.Trim().ToLowerInvariant();
            if (!Abilities.IsValid(ability))
            {
                AddError($"{path}.{property.Name}", Strings.PackAbilityUnknownHint);
            }
            else if (property.Value.ValueKind != JsonValueKind.Number || !property.Value.TryGetInt32(out var score) || score is < 1 or > 30)
            {
                AddError($"{path}.{property.Name}", Strings.PackIntegerRange1To30);
            }
            else
            {
                result[ability] = score;
            }
        }

        if (result.Count == 0 && value.ValueKind == JsonValueKind.Object && !value.EnumerateObject().Any())
        {
            AddError(path, Strings.PackCannotBeEmpty);
        }

        return result;
    }

    private Dictionary<string, JsonElement> ClassSpecific(string path, Dictionary<string, JsonElement>? values)
    {
        var result = new Dictionary<string, JsonElement>(StringComparer.Ordinal);
        if (values is null)
        {
            return result;
        }

        if (values.Count > MaxClassSpecificEntries)
        {
            AddError(path, string.Format(Strings.PackMaxValues, MaxClassSpecificEntries));
            return result;
        }

        foreach (var (key, value) in values)
        {
            if (key.Length is 0 or > IndexMaxLength || !key.All(c => char.IsAsciiLetterOrDigit(c) || c is '_' or '-'))
            {
                AddError($"{path}.{key}", Strings.PackKeyInvalidChars);
                continue;
            }

            result[key] = value.Clone();
        }

        return result;
    }

    private ClassSpellList? ClassSpellListOf(string path, JsonElement? value)
    {
        if (value is not { ValueKind: not (JsonValueKind.Null or JsonValueKind.Undefined) } list)
        {
            return null;
        }

        var spells = new List<string>();
        var classes = new List<string>();
        void Entry(string entryPath, JsonElement entry)
        {
            if (entry.ValueKind == JsonValueKind.String && entry.GetString()?.Trim() is { Length: > 0 } spell)
            {
                spells.Add(spell);
                _classSpellListReferences.Add((entryPath, spell));
            }
            else if (entry.ValueKind == JsonValueKind.Object && entry.TryGetProperty("class", out var classValue)
                     && classValue.ValueKind == JsonValueKind.String && classValue.GetString()?.Trim() is { Length: > 0 } classIndex
                     && entry.EnumerateObject().Count() == 1)
            {
                if (_classes.ContainsKey(classIndex))
                {
                    classes.Add(classIndex);
                }
                else
                {
                    AddError($"{entryPath}.class", string.Format(Strings.PackClassNotInCatalog, classIndex));
                }
            }
            else
            {
                AddError(entryPath, Strings.PackSpellListEntry);
            }
        }

        if (list.ValueKind == JsonValueKind.Array)
        {
            var i = 0;
            foreach (var entry in list.EnumerateArray())
            {
                Entry($"{path}[{i++}]", entry);
            }
        }
        else
        {
            Entry(path, list);
        }

        return new ClassSpellList(spells.Distinct(StringComparer.Ordinal).ToList(), classes.Distinct(StringComparer.Ordinal).ToList());
    }

    private void CheckClassSpellListReferences(ContentPackRows rows)
    {
        if (_classSpellListReferences.Count == 0)
        {
            return;
        }

        var spells = (_context.Spells ?? new Dictionary<string, string>()).Where(s => IsOtherSource(s.Value)).Select(s => s.Key)
            .Concat(rows.Spells.Select(s => s.Index))
            .ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index) in _classSpellListReferences.Where(r => !spells.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackSpellNotFoundInSrdPacks, index));
        }
    }

    private void Feats(List<PackFeatJson?>? feats, ContentPackRows rows)
    {
        ForEach("feats", feats, (path, feat) =>
        {
            if (feat.Starter == true && feat.CreationOnly == false)
            {
                AddError($"{path}.creationOnly", Strings.PackStarterFeatCreationOnly);
            }

            Option(path, new PackOptionJson
            {
                Index = feat.Index,
                Name = feat.Name,
                Localized = feat.Localized,
                Trigger = feat.Trigger,
                Sound = feat.Sound,
                Description = feat.Description,
                PrerequisitesText = feat.PrerequisitesText,
                Prerequisites = feat.Prerequisites,
                Modifiers = feat.Modifiers,
                Triggers = feat.Triggers,
                Counters = feat.Counters,
                CounterSources = feat.CounterSources,
                CounterActions = feat.CounterActions,
                AbilityIncrease = feat.AbilityIncrease,
                Grants = feat.Grants,
                Resource = feat.Resource,
                Choices = feat.Choices,
                Provenance = feat.Provenance,
            }, OptionSets.Feats, rows, NullableText($"{path}.category", feat.Category, OptionDefinition.CategoryMaxLength),
            creationOnly: feat.CreationOnly == true || feat.Starter == true,
            starter: feat.Starter == true,
            repeatable: feat.Repeatable == true);
        });
        rows.Feats = rows.Options.Count(o => o.SetId == OptionSets.Feats);
    }
}
