using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class PackUsages
{
    public static async Task<IReadOnlyList<PackAffectedCharacter>> FindAsync(
        AppDbContext db,
        string packId,
        IReadOnlyDictionary<(string Type, string Index), PackContentUse> changes,
        CancellationToken cancellationToken)
    {
        if (changes.Count == 0)
        {
            return [];
        }

        var uses = new List<(Guid CharacterId, PackContentUse Use)>();
        List<string> Of(string type) => changes.Keys.Where(k => k.Type == type).Select(k => k.Index).ToList();
        bool Add(Guid id, string type, string? index)
        {
            if (index is null || !changes.TryGetValue((type, index), out var use))
            {
                return false;
            }

            uses.Add((id, use));
            return true;
        }

        var races = Of("races");
        var subraces = Of("subraces");
        var backgrounds = Of("backgrounds");
        var spells = Of("spells");
        foreach (var c in await db.Set<Dnd5eCharacter>().AsNoTracking()
            .Where(c => races.Contains(c.RaceIndex!) || subraces.Contains(c.SubraceIndex!) || backgrounds.Contains(c.BackgroundIndex!) || spells.Contains(c.ConcentratingOnSpellIndex!))
            .Select(c => new { c.Id, c.RaceIndex, c.SubraceIndex, c.BackgroundIndex, c.ConcentratingOnSpellIndex })
            .ToListAsync(cancellationToken))
        {
            Add(c.Id, "races", c.RaceIndex);
            Add(c.Id, "subraces", c.SubraceIndex);
            Add(c.Id, "backgrounds", c.BackgroundIndex);
            Add(c.Id, "spells", c.ConcentratingOnSpellIndex);
        }

        var classes = Of("classes");
        var subclasses = Of("subclasses");
        foreach (var l in await db.Set<CharacterClassLevel>().AsNoTracking()
            .Where(l => classes.Contains(l.ClassIndex) || subclasses.Contains(l.SubclassIndex!))
            .Select(l => new { l.CharacterId, l.ClassIndex, l.SubclassIndex })
            .ToListAsync(cancellationToken))
        {
            Add(l.CharacterId, "classes", l.ClassIndex);
            Add(l.CharacterId, "subclasses", l.SubclassIndex);
        }

        foreach (var s in await db.Set<CharacterSpell>().AsNoTracking()
            .Where(s => spells.Contains(s.SpellIndex))
            .Select(s => new { s.CharacterId, s.SpellIndex })
            .ToListAsync(cancellationToken))
        {
            Add(s.CharacterId, "spells", s.SpellIndex);
        }

        var creatures = Of("creatures");
        foreach (var c in await db.Set<CharacterCompanion>().AsNoTracking()
            .Where(c => creatures.Contains(c.BeastIndex))
            .Select(c => new { c.CharacterId, c.BeastIndex })
            .ToListAsync(cancellationToken))
        {
            Add(c.CharacterId, "creatures", c.BeastIndex);
        }

        if (ContentSnapshot.PickTypes.Any(t => Of(t).Count > 0))
        {
            var choices = await db.Set<CharacterChoice>().AsNoTracking().ToListAsync(cancellationToken);
            foreach (var pick in choices.GroupBy(c => c.CharacterId).SelectMany(g => ActivePickList.Of(g).Select(p => (Id: g.Key, p.Item.Index))))
            {
                _ = Add(pick.Id, ContentSnapshot.FeatsType, pick.Index) || Add(pick.Id, ContentSnapshot.OptionsType, pick.Index);
            }
        }

        var items = Of("items");
        if (items.Count > 0)
        {
            var templates = await db.ItemTemplates.AsNoTracking()
                .Where(t => t.CampaignId == null && t.Source == packId && items.Contains(t.Index!))
                .ToDictionaryAsync(t => t.Id, t => t.Index!, cancellationToken);
            var ids = templates.Keys.ToList();
            foreach (var i in await db.CharacterItems.AsNoTracking()
                .Where(i => i.TemplateId != null && ids.Contains(i.TemplateId.Value))
                .Select(i => new { i.CharacterId, TemplateId = i.TemplateId!.Value })
                .ToListAsync(cancellationToken))
            {
                Add(i.CharacterId, "items", templates[i.TemplateId]);
            }
        }

        return await DescribeAsync(db, uses, cancellationToken);
    }

    private static async Task<IReadOnlyList<PackAffectedCharacter>> DescribeAsync(
        AppDbContext db, List<(Guid CharacterId, PackContentUse Use)> uses, CancellationToken cancellationToken)
    {
        var ids = uses.Select(u => u.CharacterId).Distinct().ToList();
        if (ids.Count == 0)
        {
            return [];
        }

        var characters = await db.Characters.AsNoTracking()
            .Where(c => ids.Contains(c.Id))
            .Select(c => new
            {
                c.Id,
                c.Name,
                c.CampaignId,
                Owner = db.Users.Where(u => u.Id == c.OwnerUserId).Select(u => u.DisplayName).FirstOrDefault(),
            })
            .ToListAsync(cancellationToken);
        return characters
            .Select(c => new PackAffectedCharacter(
                c.Id,
                c.CampaignId,
                c.Name,
                c.Owner,
                uses.Where(u => u.CharacterId == c.Id)
                    .Select(u => u.Use)
                    .Distinct()
                    .OrderBy(u => u.Type, StringComparer.Ordinal)
                    .ThenBy(u => u.Index, StringComparer.Ordinal)
                    .ToList()))
            .OrderBy(c => c.Name, StringComparer.Ordinal)
            .ThenBy(c => c.Id)
            .ToList();
    }
}
