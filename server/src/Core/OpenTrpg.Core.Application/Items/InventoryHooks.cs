using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Items;

namespace OpenTrpg.Core.Application.Items;

public sealed class InventoryHooks(CampaignSystems systems)
{
    public async Task ChangedAsync(Character character, string kind, Guid? itemId, CancellationToken cancellationToken)
    {
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        await system.Items.OnInventoryChangedAsync(new CharacterRef(character), new InventoryChange(kind, itemId), cancellationToken);
    }

    public async Task EnsureUnlockedAsync(Character character, CharacterItem entry, string use, string field, CancellationToken cancellationToken)
    {
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        if (system.Items.EntryLockProblem(entry, use) is { } problem)
        {
            throw AppException.Validation(field, problem);
        }
    }

    public async Task EnsureCanEquipAsync(Character character, CharacterItem item, IReadOnlyDictionary<Guid, ItemTemplate> templates, CancellationToken cancellationToken)
    {
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        if (await system.Items.EquipProblemAsync(new CharacterRef(character), item, templates, cancellationToken) is { } problem)
        {
            throw DomainException.RuleViolation(problem);
        }
    }
}
