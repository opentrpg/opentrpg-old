using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class GetRaceHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<RaceDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var race = await catalog.GetRaceAsync(index, cancellationToken) ?? throw CatalogErrors.RaceNotFound();
        var subraces = await catalog.ListSubracesAsync(race.Index, cancellationToken);
        var extensions = await catalog.ListRaceExtensionsAsync([race.Index], cancellationToken);
        var raceTraits = race.TraitIndexes.Concat(extensions.SelectMany(e => e.TraitIndexes)).Distinct().ToList();
        var grants = extensions.Aggregate(race.Grants, (all, extension) => all.Merge(extension.Grants));
        var heightWeight = extensions.Select(e => e.HeightWeight).LastOrDefault(t => t is not null) ?? race.HeightWeight;
        var traitIndexes = raceTraits.Concat(subraces.SelectMany(s => s.TraitIndexes)).Distinct().ToList();
        var traits = (await catalog.ListTraitsAsync(traitIndexes, cancellationToken)).ToDictionary(t => t.Index);
        var resolved = await texts.GetAsync(cancellationToken);
        var t = resolved.For(race.Source, race.LocalizedJson);
        var names = await OriginOptionNames.LoadAsync(catalog, subraces.Select(s => s.Choices).Append(race.Choices), resolved, cancellationToken);

        return new RaceDetailDto(
            race.Index,
            t.Text("name", race.Name),
            race.Speed,
            race.Size,
            t.Text("sizeDescription", race.SizeDescription),
            CatalogJson.AbilityBonuses(race.AbilityBonusesJson),
            race.Languages,
            t.Text("age", race.Age),
            t.Text("alignment", race.Alignment),
            Traits(raceTraits, traits, resolved),
            subraces.Select(s => Subrace(s, traits, resolved, names)).ToList(),
            race.Source)
        {
            Choices = RaceChoicesDto.From(race.Choices, resolved, race.Source, names),
            Resistances = race.Resistances,
            Grants = OriginGrantsDto.From(grants, resolved, race.Source),
            HeightWeight = HeightWeightDto.From(heightWeight),
            Provenance = CatalogProvenance.Parse(race.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    private static SubraceDto Subrace(SubraceDefinition s, IReadOnlyDictionary<string, TraitDefinition> traits, ContentTexts resolved, Func<string, OriginOption, string> names)
    {
        var t = resolved.For(s.Source, s.LocalizedJson);
        return new SubraceDto(
            s.Index, t.Text("name", s.Name), t.Text("description", s.Description), CatalogJson.AbilityBonuses(s.AbilityBonusesJson), Traits(s.TraitIndexes, traits, resolved))
        {
            Choices = RaceChoicesDto.From(s.Choices, resolved, s.Source, names),
            Resistances = s.Resistances,
            Speed = s.Speed,
            Grants = OriginGrantsDto.From(s.Grants, resolved, s.Source),
            HeightWeight = HeightWeightDto.From(s.HeightWeight),
            Source = s.Source,
            Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }

    private static List<TraitDto> Traits(IEnumerable<string> indexes, IReadOnlyDictionary<string, TraitDefinition> traits, ContentTexts resolved) =>
        indexes.Select(i => traits.GetValueOrDefault(i)).OfType<TraitDefinition>().Select(t => TraitDto.From(t, resolved)).ToList();
}
