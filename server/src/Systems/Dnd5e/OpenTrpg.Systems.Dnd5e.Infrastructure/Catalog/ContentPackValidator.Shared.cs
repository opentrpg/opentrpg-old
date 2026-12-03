using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    private readonly List<(string Path, string Index)> _sharedTraitReferences = [];
    private readonly HashSet<string> _sharedTraits = new(StringComparer.Ordinal);
    private readonly List<(string Path, string Index, bool Subrace)> _traitOwnerReferences = [];

    private void Skills(List<PackSkillJson?>? skills, ContentPackRows rows)
    {
        if (skills is null)
        {
            return;
        }

        if (!IsBasePack)
        {
            AddError("skills", Strings.PackOnlyBaseDefinesSkills);
            return;
        }

        ForEach("skills", skills, (path, skill) =>
        {
            var index = Index($"{path}.index", "skills", skill.Index);
            var name = RequiredText($"{path}.name", skill.Name, NameMaxLength);
            var ability = skill.Ability?.Trim().ToLowerInvariant();
            if (string.IsNullOrEmpty(ability) || !Abilities.IsValid(ability))
            {
                AddError($"{path}.ability", Strings.PackAbilityUnknownHint);
                ability = null;
            }

            var description = Paragraphs($"{path}.description", skill.Description);
            if (index is null || ability is null)
            {
                return;
            }

            _skills[index] = name;
            rows.Skills.Add(new SkillDefinition { Index = index, Name = name, LocalizedJson = Localized(path, skill, skill.Localized), AbilityIndex = ability, Description = description });
        });
    }

    private void SharedTraits(List<PackSharedTraitJson?>? traits, ContentPackRows rows)
    {
        ForEach("traits", traits, (path, trait) =>
        {
            var index = Index($"{path}.index", "traits", trait.Index);
            var name = RequiredText($"{path}.name", trait.Name, NameMaxLength);
            var description = Paragraphs($"{path}.description", trait.Description);
            var races = new List<string>();
            ForEachText($"{path}.races", trait.Races, (racePath, race) =>
            {
                if (Reference(racePath, race) is { } raceIndex && !races.Contains(raceIndex))
                {
                    races.Add(raceIndex);
                    _traitOwnerReferences.Add((racePath, raceIndex, false));
                }
            });
            var subraces = new List<string>();
            ForEachText($"{path}.subraces", trait.Subraces, (subracePath, subrace) =>
            {
                if (Reference(subracePath, subrace) is { } subraceIndex && !subraces.Contains(subraceIndex))
                {
                    subraces.Add(subraceIndex);
                    _traitOwnerReferences.Add((subracePath, subraceIndex, true));
                }
            });
            var resource = Resource($"{path}.resource", trait.Resource);
            var triggers = Triggers($"{path}.triggers", trait.Triggers);
            var counters = Counters(path, trait.Counters, trait.CounterSources, trait.CounterActions);
            if (index is null)
            {
                return;
            }

            _sharedTraits.Add(index);
            rows.Traits.Add(new TraitDefinition
            {
                Index = index,
                Name = name,
                LocalizedJson = Localized(path, trait, trait.Localized),
                Description = description,
                RaceIndexes = races,
                SubraceIndexes = subraces,
                ResourceJson = resource,
                TriggersJson = triggers,
                CountersJson = counters,
                ProvenanceJson = Provenance(path, trait.Provenance),
                Source = _id,
            });
        });
    }

    private void CheckSharedTraitReferences(ContentPackRows rows)
    {
        foreach (var (path, index) in _sharedTraitReferences.Where(r => !_sharedTraits.Contains(r.Index)))
        {
            AddError(path, string.Format(Strings.PackTraitNotInPack, index));
        }

        var races = rows.Races.Select(r => r.Index).ToHashSet(StringComparer.Ordinal);
        var subraces = rows.Subraces.Select(r => r.Index).ToHashSet(StringComparer.Ordinal);
        foreach (var (path, index, subrace) in _traitOwnerReferences)
        {
            if (subrace ? !subraces.Contains(index) : !races.Contains(index) && _context.Races?.ContainsKey(index) != true)
            {
                AddError(path, subrace
                    ? string.Format(Strings.PackSubraceNotInPack, index)
                    : string.Format(Strings.PackRaceNotFound, index));
            }
        }
    }
}
