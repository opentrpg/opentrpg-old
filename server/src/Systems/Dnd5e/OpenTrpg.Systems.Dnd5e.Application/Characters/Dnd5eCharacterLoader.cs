using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions.Persistence;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record LoadedDnd5eCharacter(Dnd5eCharacter Character, CampaignRole Role)
{
    public bool IsDm => Role.IsAtLeast(CampaignRole.DM);
}

public sealed class Dnd5eCharacterLoader(IDnd5eCharacterRepository characters, ICampaignAccess access, CatalogScopeContext scope)
{
    public async Task<LoadedDnd5eCharacter> LoadAsync(Guid characterId, Guid actorUserId, CancellationToken cancellationToken = default)
    {
        var character = await characters.GetWithDetailsAsync(characterId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        var role = await access.GetRoleAsync(character.CampaignId, actorUserId, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        await scope.UseCampaignAsync(character.CampaignId, cancellationToken);
        return new LoadedDnd5eCharacter(character, role);
    }

    public async Task<Dnd5eCharacter> LoadAsync(Character character, CancellationToken cancellationToken = default)
    {
        var loaded = await characters.GetWithDetailsAsync(character.Id, cancellationToken) ?? throw CharacterErrors.CharacterNotFound();
        await scope.UseCampaignAsync(loaded.CampaignId, cancellationToken);
        return loaded;
    }
}
