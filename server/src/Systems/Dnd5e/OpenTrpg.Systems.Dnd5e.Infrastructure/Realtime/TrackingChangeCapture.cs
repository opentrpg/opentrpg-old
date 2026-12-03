using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.ChangeTracking;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Infrastructure.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Realtime;

internal sealed class TrackingChangeCapture : ITrackingChanges
{
    private const string CharacterIdProperty = "CharacterId";
    private static readonly HashSet<string> CharacterFields = [nameof(Character.Version), nameof(Character.UpdatedAt)];
    private static readonly HashSet<string> SheetFields = [nameof(Dnd5eCharacter.HitPointsCurrent), nameof(Dnd5eCharacter.TemporaryHitPoints)];
    private static readonly HashSet<string> ResourceFields = [nameof(CharacterResource.Used)];

    private readonly AppDbContext _db;
    private readonly Dictionary<Guid, TrackingChange?> _saved = [];
    private Dictionary<Guid, TrackingChange?> _saving = [];
    private bool _failed;

    public TrackingChangeCapture(AppDbContext db)
    {
        _db = db;
        db.SavingChanges += (_, _) => _saving = Capture();
        db.SavedChanges += (_, _) => Commit();
        db.SaveChangesFailed += (_, _) => _saving = [];
    }

    public TrackingChange? Take(Guid characterId) => _saved.Remove(characterId, out var change) && !_failed ? change : null;

    private void Commit()
    {
        foreach (var (id, change) in _saving)
        {
            _saved[id] = _saved.TryGetValue(id, out var earlier)
                ? earlier is null || change is null ? null : earlier with { Character = change.Character }
                : change;
        }

        _saving = [];
    }

    private Dictionary<Guid, TrackingChange?> Capture()
    {
        try
        {
            return Classify();
        }
        catch (Exception)
        {
            _failed = true;
            return [];
        }
    }

    private Dictionary<Guid, TrackingChange?> Classify()
    {
        _db.ChangeTracker.DetectChanges();
        var entries = _db.ChangeTracker.Entries().Where(e => e.State is not (EntityState.Unchanged or EntityState.Detached)).ToList();
        var touched = new Dictionary<Guid, bool>();
        var unattributed = false;
        foreach (var entry in entries)
        {
            switch (entry.Entity)
            {
                case Character character:
                    Mark(touched, character.Id, Only(entry, CharacterFields));
                    break;
                case Dnd5eCharacter sheet:
                    Mark(touched, sheet.Id, Only(entry, SheetFields));
                    break;
                case CharacterResource resource:
                    Mark(touched, resource.CharacterId, Only(entry, ResourceFields));
                    break;
                default:
                    if (entry.Metadata.FindProperty(CharacterIdProperty) is { } property
                        && entry.Property(property.Name).CurrentValue is Guid owner)
                    {
                        Mark(touched, owner, false);
                    }
                    else
                    {
                        unattributed = true;
                    }

                    break;
            }
        }

        return touched.ToDictionary(t => t.Key, t => t.Value && !unattributed ? Change(t.Key, entries) : null);
    }

    private TrackingChange? Change(Guid characterId, List<EntityEntry> entries)
    {
        var character = entries.FirstOrDefault(e => e.Entity is Character c && c.Id == characterId);
        var sheet = _db.ChangeTracker.Entries<Dnd5eCharacter>().FirstOrDefault(e => e.Entity.Id == characterId);
        if (character is null || sheet is null)
        {
            return null;
        }

        var used = sheet.Entity.Resources.ToDictionary(r => r.Id, r => r.Used);
        foreach (var entry in entries.Where(e => e.Entity is CharacterResource r && r.CharacterId == characterId))
        {
            used[((CharacterResource)entry.Entity).Id] = Original<int>(entry, nameof(CharacterResource.Used));
        }

        var before = new TrackingValues(
            Original<int>(sheet, nameof(Dnd5eCharacter.HitPointsCurrent)),
            Original<int>(sheet, nameof(Dnd5eCharacter.TemporaryHitPoints)),
            used);
        return new TrackingChange(sheet.Entity, Original<int>(character, nameof(Character.Version)), before);
    }

    private static T Original<T>(EntityEntry entry, string property) => (T)entry.Property(property).OriginalValue!;

    private static bool Only(EntityEntry entry, HashSet<string> allowed) =>
        entry.State == EntityState.Modified
        && entry.Properties.Where(p => p.IsModified && !Equals(p.OriginalValue, p.CurrentValue)).All(p => allowed.Contains(p.Metadata.Name))
        && entry.References.All(r => !r.IsModified)
        && entry.Collections.All(c => !c.IsModified);

    private static void Mark(Dictionary<Guid, bool> touched, Guid characterId, bool eligible) =>
        touched[characterId] = eligible && touched.GetValueOrDefault(characterId, true);
}
