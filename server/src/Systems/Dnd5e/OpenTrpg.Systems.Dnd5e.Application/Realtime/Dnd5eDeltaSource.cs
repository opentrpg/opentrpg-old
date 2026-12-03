using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Campaigns;
using OpenTrpg.Systems.Dnd5e.Application.Abstractions;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Realtime;

public sealed class Dnd5eDeltaSource(
    ITrackingChanges changes,
    ICharacterSheetService sheets,
    Dnd5eSheetSystem sheetSystem,
    ICampaignRepository campaigns) : ICharacterDeltaSource
{
    private sealed record Views(JsonObject Detail, JsonObject Member, JsonObject Line);

    public async Task<CharacterDelta?> TakeAsync(Guid characterId, CancellationToken cancellationToken = default)
    {
        if (changes.Take(characterId) is not { } change || change.Character.Character.Version <= change.BaseVersion)
        {
            return null;
        }

        var character = change.Character;
        var delta = TrackingDelta.Between(change);
        var full = Wire(delta.Full());
        var after = await ViewsAsync(character, cancellationToken);
        var current = character.Tracking;
        character.RestoreTracking(change.Before);
        Views before;
        try
        {
            before = await ViewsAsync(character, cancellationToken);
        }
        finally
        {
            character.RestoreTracking(current);
        }

        Dnd5eDeltaPatch.Detail(before.Detail, full);
        Dnd5eDeltaPatch.PartyMember(before.Member, full);
        Dnd5eDeltaPatch.Line(before.Line, full);
        if (!JsonNode.DeepEquals(before.Detail, after.Detail) || !JsonNode.DeepEquals(before.Member, after.Member) || !JsonNode.DeepEquals(before.Line, after.Line))
        {
            return null;
        }

        return new CharacterDelta(full, Wire(delta.Shared()), await ViewersAsync(character, cancellationToken));
    }

    private async Task<Views> ViewsAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var detail = Dnd5eCharacterParts.ToJsonObject(await sheets.BuildSystemDetailAsync(character, cancellationToken));
        var member = Dnd5eCharacterParts.ToJsonObject((await sheets.BuildPartyAsync([character], cancellationToken))[0]);
        var reference = new CharacterRef(character.Character, character);
        var sheet = (await sheetSystem.CalculateManyAsync([reference], cancellationToken))[character.Id];
        var line = sheetSystem.BuildRosterLine(reference, sheet, true).Fields;
        return new Views(Wire(detail), Wire(member), Wire(line));
    }

    private async Task<IReadOnlyCollection<Guid>> ViewersAsync(Dnd5eCharacter character, CancellationToken cancellationToken)
    {
        var members = await campaigns.ListMembersAsync(character.CampaignId, cancellationToken);
        var viewers = members
            .Where(m => Enum.TryParse<CampaignRole>(m.Role, out var role) && role.IsAtLeast(CampaignRole.DM))
            .Select(m => m.UserId)
            .ToHashSet();
        if (character.OwnerUserId is { } owner)
        {
            viewers.Add(owner);
        }

        return viewers;
    }

    private static JsonObject Wire(JsonObject value) => JsonNode.Parse(value.ToJsonString())!.AsObject();
}
