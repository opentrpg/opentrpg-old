using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class GetSpellHandler(ICatalogRepository catalog, IContentTextSource texts)
{
    public async Task<SpellDetailDto> HandleAsync(string index, CancellationToken cancellationToken = default)
    {
        var s = await catalog.GetSpellAsync(index, cancellationToken) ?? throw CatalogErrors.SpellNotFound();
        var resolved = await texts.GetAsync(cancellationToken);
        var t = resolved.For(s.Source, s.LocalizedJson);
        var expansions = SpellExpansionDto.Lookup(await catalog.ListSubclassesWithExpandedSpellsAsync(cancellationToken), resolved, [s]);
        var ritualFor = (await catalog.ListClassesAsync(cancellationToken))
            .Where(c => c.Spellcasting?.TreatAsRitual?.Contains(s.Index, StringComparer.Ordinal) ?? false)
            .Select(c => c.Index)
            .ToList();
        return new SpellDetailDto(
            s.Index,
            t.Text("name", s.Name),
            s.Level,
            s.School,
            s.CastingTime,
            s.Range,
            s.Components,
            t.NullableText("material", s.Material),
            s.Duration,
            s.IsConcentration,
            s.IsRitual,
            t.Paragraphs("description", s.Description),
            t.Paragraphs("higherLevel", s.HigherLevel),
            s.ClassIndexes,
            s.SubclassIndexes,
            s.AttackType,
            CatalogJson.SpellDamage(s.DamageJson),
            CatalogJson.LevelMap(s.HealJson),
            s.DcAbility,
            s.Source,
            s.Category.ToString(),
            expansions[s.Index].ToList())
        {
            RitualForClasses = ritualFor,
            Tags = s.Tags,
            Trigger = Core.Application.Requirements.ElementConditions.Trigger(t.NullableText("trigger", s.Trigger)),
            Sound = s.Sound,
            Provenance = CatalogProvenance.Parse(s.ProvenanceJson),
            Language = t.Language,
            Original = t.Original,
        };
    }
}
