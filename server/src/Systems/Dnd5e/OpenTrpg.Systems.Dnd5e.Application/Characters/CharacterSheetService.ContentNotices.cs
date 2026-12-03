using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using Types = OpenTrpg.Systems.Dnd5e.Domain.Characters.ContentSnapshot;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed partial class CharacterSheetService
{
    private static bool Missing(IReadOnlyList<InvalidChoice> notices, string type, string? index, bool missing) =>
        missing && !ChoiceValidity.IsRemoved(notices, type, index);

    private static bool ClassMissing(IReadOnlyList<InvalidChoice> notices, SheetCatalog sheetCatalog, CharacterClassLevel level) =>
        Missing(notices, Types.ClassesType, level.ClassIndex, sheetCatalog.Class(level.ClassIndex) is null)
        || Missing(notices, Types.SubclassesType, level.SubclassIndex, level.SubclassIndex is not null && sheetCatalog.Subclass(level.SubclassIndex) is null);

    private async Task<IReadOnlyList<InvalidChoice>> ContentNoticesAsync(
        Dnd5eCharacter character,
        SheetCatalog sheetCatalog,
        IReadOnlyDictionary<Guid, ItemTemplate> templates,
        CancellationToken cancellationToken)
    {
        var snapshots = character.ContentSnapshots.Where(s => !Types.PickTypes.Contains(s.Type)).ToList();
        if (snapshots.Count == 0)
        {
            return [];
        }

        bool Noted(string type, string? index) => index is not null && snapshots.Any(s => s.Matches(type, index));
        var uses = new List<ContentUse>();
        void Add(string type, string? index, string? name, int level = 0, string? classIndex = null)
        {
            if (Noted(type, index))
            {
                uses.Add(new ContentUse(type, index!, name ?? index!, name is not null, level, classIndex));
            }
        }

        foreach (var c in character.OrderedClasses)
        {
            Add(Types.ClassesType, c.ClassIndex, sheetCatalog.Class(c.ClassIndex) is null ? null : sheetCatalog.ClassName(c.ClassIndex), c.Level, c.ClassIndex);
            Add(Types.SubclassesType, c.SubclassIndex, sheetCatalog.SubclassName(c.SubclassIndex), c.Level, c.ClassIndex);
        }

        Add(Types.RacesType, character.RaceIndex, sheetCatalog.RaceName(character.RaceIndex));
        Add(Types.SubracesType, character.SubraceIndex, sheetCatalog.SubraceName(character.SubraceIndex));
        Add(Types.BackgroundsType, character.BackgroundIndex, sheetCatalog.BackgroundName(character.BackgroundIndex));
        foreach (var s in character.Spells)
        {
            Add(Types.SpellsType, s.SpellIndex, sheetCatalog.Spell(s.SpellIndex) is { } spell ? sheetCatalog.Texts.Name(spell.Source, spell.LocalizedJson, spell.Name) : null, 0, s.ClassIndex == CharacterSpell.OriginClassIndex ? null : s.ClassIndex);
        }

        if (character.ConcentratingOnSpellIndex is { } concentration && Noted(Types.SpellsType, concentration))
        {
            Add(Types.SpellsType, concentration, await catalog.GetSpellAsync(concentration, cancellationToken) is { } focus ? sheetCatalog.Texts.Name(focus.Source, focus.LocalizedJson, focus.Name) : null);
        }

        if (snapshots.Any(s => s.Type == Types.CreaturesType))
        {
            foreach (var companion in await companions.ListByCharacterAsync(character.Id, cancellationToken))
            {
                Add(Types.CreaturesType, companion.BeastIndex, (await beasts.FindAsync(companion.BeastIndex, cancellationToken))?.Name);
            }
        }

        var items = character.Items
            .Select(i => InventoryView.TemplateOf(templates, i.TemplateId))
            .OfType<ItemTemplate>()
            .Where(t => t.IsCatalog && Noted(Types.ItemsType, t.Index))
            .DistinctBy(t => t.Id)
            .ToList();
        foreach (var pack in items.GroupBy(t => t.Source, StringComparer.Ordinal))
        {
            var present = await catalog.ListPackElementIndexesAsync(pack.Key, Types.ItemsType, cancellationToken);
            foreach (var template in pack)
            {
                uses.Add(new ContentUse(Types.ItemsType, template.Index!, sheetCatalog.Texts.Name(template.Source, template.LocalizedJson, template.Name), present.Contains(template.Index!)));
            }
        }

        return ChoiceValidity.ContentNotices(snapshots, uses);
    }
}
