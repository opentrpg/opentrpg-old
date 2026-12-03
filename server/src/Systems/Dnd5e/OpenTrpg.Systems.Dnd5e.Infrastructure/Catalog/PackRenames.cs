using Microsoft.EntityFrameworkCore;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal static class PackRenames
{
    public static async Task ApplyAsync(AppDbContext db, string packId, IReadOnlyList<PackRenameRef> renames, CancellationToken cancellationToken)
    {
        foreach (var rename in renames)
        {
            await ApplyAsync(db, packId, rename, cancellationToken);
        }
    }

    private static async Task ApplyAsync(AppDbContext db, string packId, PackRenameRef rename, CancellationToken cancellationToken)
    {
        var (from, to) = (rename.From, rename.To);
        var characters = db.Set<Dnd5eCharacter>();
        switch (rename.Type)
        {
            case "races":
                await characters.Where(c => c.RaceIndex == from).ExecuteUpdateAsync(s => s.SetProperty(c => c.RaceIndex, to), cancellationToken);
                break;
            case "subraces":
                await characters.Where(c => c.SubraceIndex == from).ExecuteUpdateAsync(s => s.SetProperty(c => c.SubraceIndex, to), cancellationToken);
                break;
            case "backgrounds":
                await characters.Where(c => c.BackgroundIndex == from).ExecuteUpdateAsync(s => s.SetProperty(c => c.BackgroundIndex, to), cancellationToken);
                break;
            case "classes":
                await db.Set<CharacterClassLevel>().Where(l => l.ClassIndex == from).ExecuteUpdateAsync(s => s.SetProperty(l => l.ClassIndex, to), cancellationToken);
                await db.Set<CharacterSpell>().Where(l => l.ClassIndex == from).ExecuteUpdateAsync(s => s.SetProperty(l => l.ClassIndex, to), cancellationToken);
                await db.Set<CharacterChoice>().Where(c => c.ClassIndex == from).ExecuteUpdateAsync(s => s.SetProperty(c => c.ClassIndex, to), cancellationToken);
                break;
            case "subclasses":
                await db.Set<CharacterClassLevel>().Where(l => l.SubclassIndex == from).ExecuteUpdateAsync(s => s.SetProperty(l => l.SubclassIndex, to), cancellationToken);
                break;
            case "spells":
                await db.Set<CharacterSpell>().Where(l => l.SpellIndex == from).ExecuteUpdateAsync(s => s.SetProperty(l => l.SpellIndex, to), cancellationToken);
                await characters.Where(c => c.ConcentratingOnSpellIndex == from)
                    .ExecuteUpdateAsync(s => s.SetProperty(c => c.ConcentratingOnSpellIndex, to), cancellationToken);
                break;
            case "creatures":
                await db.Set<CharacterCompanion>().Where(c => c.BeastIndex == from).ExecuteUpdateAsync(s => s.SetProperty(c => c.BeastIndex, to), cancellationToken);
                break;
            case "items":
                await RenameItemAsync(db, packId, from, to, cancellationToken);
                break;
            case ContentSnapshot.FeatsType or ContentSnapshot.OptionsType:
                await RenamePicksAsync(db, rename, cancellationToken);
                break;
        }

        if (ContentSnapshot.Types.Contains(rename.Type))
        {
            await RenameSnapshotsAsync(db, rename, cancellationToken);
        }
    }

    private static async Task RenameItemAsync(AppDbContext db, string packId, string from, string to, CancellationToken cancellationToken)
    {
        var templates = db.ItemTemplates.Where(t => t.CampaignId == null && t.Source == packId);
        var target = await templates.Where(t => t.Index == to).Select(t => (Guid?)t.Id).FirstOrDefaultAsync(cancellationToken);
        if (target is null)
        {
            await templates.Where(t => t.Index == from).ExecuteUpdateAsync(s => s.SetProperty(t => t.Index, to), cancellationToken);
            return;
        }

        var source = await templates.Where(t => t.Index == from).Select(t => (Guid?)t.Id).FirstOrDefaultAsync(cancellationToken);
        if (source is not null)
        {
            await db.CharacterItems.Where(i => i.TemplateId == source).ExecuteUpdateAsync(s => s.SetProperty(i => i.TemplateId, target), cancellationToken);
        }
    }

    private static async Task RenamePicksAsync(AppDbContext db, PackRenameRef rename, CancellationToken cancellationToken)
    {
        var (from, to) = (rename.From, rename.To);
        var choices = await db.Set<CharacterChoice>().AsNoTracking()
            .Where(c => c.SelectedJson.Contains(from))
            .Select(c => new { c.Id, c.SelectedJson })
            .ToListAsync(cancellationToken);
        foreach (var choice in choices)
        {
            var selection = ChoiceSelection.Parse(choice.SelectedJson);
            ChoiceItem Moved(ChoiceItem item) => item.Index == from ? item with { Index = to } : item;
            var json = (selection with
            {
                Selected = [.. selection.Selected.Select(Moved)],
                Replaced = [.. selection.Replaced.Select(Moved)],
                Feat = selection.Feat is { } feat ? Moved(feat) : null,
            }).ToJson();
            if (json != choice.SelectedJson)
            {
                await db.Set<CharacterChoice>().Where(c => c.Id == choice.Id).ExecuteUpdateAsync(s => s.SetProperty(c => c.SelectedJson, json), cancellationToken);
            }
        }
    }

    private static async Task RenameSnapshotsAsync(AppDbContext db, PackRenameRef rename, CancellationToken cancellationToken)
    {
        var (from, to) = (rename.From, rename.To);
        var snapshots = await db.Set<Dnd5eCharacter>().AsNoTracking()
            .Where(c => c.ContentSnapshotsJson.Contains(from))
            .Select(c => new { c.Id, c.ContentSnapshotsJson })
            .ToListAsync(cancellationToken);
        foreach (var row in snapshots)
        {
            var json = ContentSnapshotList.Serialize(ContentSnapshotList.Rename(ContentSnapshotList.Parse(row.ContentSnapshotsJson), rename.Type, from, to));
            await db.Set<Dnd5eCharacter>().Where(c => c.Id == row.Id).ExecuteUpdateAsync(s => s.SetProperty(c => c.ContentSnapshotsJson, json), cancellationToken);
        }
    }
}
