using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Abstractions.Persistence;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Characters;

public sealed class CharacterViews(CampaignSystems systems, IUserRepository users, IChangeRequestRepository changeRequests)
{
    public Task<CharacterDetailDto> BuildDetailAsync(Character character, CancellationToken cancellationToken = default) =>
        BuildDetailAsync(new CharacterRef(character), cancellationToken);

    public async Task<CharacterDetailDto> BuildDetailAsync(CharacterRef reference, CancellationToken cancellationToken = default)
    {
        var character = reference.Character;
        var system = await systems.ForCharacterAsync(character, cancellationToken);
        var systemFields = await system.Sheets.BuildDetailAsync(reference, cancellationToken);
        var ownerName = character.OwnerUserId is { } ownerId
            ? (await users.GetDisplayNamesAsync([ownerId], cancellationToken)).GetValueOrDefault(ownerId)
            : null;
        var pending = await changeRequests.ListViewsAsync(
            new ChangeRequestQuery(CharacterId: character.Id, Status: ChangeRequestStatus.Pending),
            cancellationToken);

        return new CharacterDetailDto
        {
            Id = character.Id,
            CampaignId = character.CampaignId,
            OwnerUserId = character.OwnerUserId,
            OwnerDisplayName = ownerName,
            PreviousOwnerName = character.IsAwaitingAssignment ? character.PreviousOwnerName : null,
            Name = character.Name,
            Status = character.Status.ToString(),
            CopperPieces = character.Money,
            Notes = character.Notes,
            Backstory = character.Backstory,
            PersonalityTraits = character.PersonalityTraits,
            Ideals = character.Ideals,
            Bonds = character.Bonds,
            Flaws = character.Flaws,
            HeightInches = character.HeightInches,
            WeightPounds = character.WeightPounds,
            PortraitFileId = character.PortraitFileId,
            PortraitUrl = FileUrls.For(character.PortraitFileId),
            CreatedAt = character.CreatedAt,
            UpdatedAt = character.UpdatedAt,
            PendingChangeRequests = pending.Select(ChangeRequestDto.From).ToList(),
            SystemFields = JsonFields.From(WithoutCoreFields(systemFields, DetailCoreFields)),
        };
    }

    public async Task<IReadOnlyList<CharacterSummaryDto>> BuildSummariesAsync(
        Guid campaignId,
        IReadOnlyList<Character> characters,
        Guid viewerUserId,
        bool viewerIsDm,
        CancellationToken cancellationToken = default)
    {
        var system = await systems.ForCampaignAsync(campaignId, cancellationToken);
        var references = characters.Select(c => new CharacterRef(c)).ToList();
        var sheets = await system.Sheets.CalculateManyAsync(references, cancellationToken);
        var ownerIds = characters.Select(c => c.OwnerUserId).OfType<Guid>().Distinct().ToList();
        var owners = await users.GetDisplayNamesAsync(ownerIds, cancellationToken);

        return references
            .OrderBy(r => r.Character.Name, StringComparer.InvariantCultureIgnoreCase)
            .ThenBy(r => r.Id)
            .Select(r =>
            {
                var c = r.Character;
                var line = system.Sheets.BuildRosterLine(r, sheets[c.Id], c.CanViewSheet(viewerUserId, viewerIsDm));
                return new CharacterSummaryDto
                {
                    Id = c.Id,
                    CampaignId = c.CampaignId,
                    OwnerUserId = c.OwnerUserId,
                    OwnerDisplayName = c.OwnerUserId is { } owner ? owners.GetValueOrDefault(owner) : null,
                    PreviousOwnerName = c.IsAwaitingAssignment ? c.PreviousOwnerName : null,
                    Name = c.Name,
                    Status = c.Status.ToString(),
                    PortraitUrl = FileUrls.For(c.PortraitFileId),
                    SystemFields = JsonFields.From(WithoutCoreFields(line.Fields, SummaryCoreFields)),
                };
            })
            .ToList();
    }

    private static readonly HashSet<string> DetailCoreFields = new(StringComparer.OrdinalIgnoreCase)
    {
        "id", "campaignId", "ownerUserId", "ownerDisplayName", "name", "status", "copperPieces", "notes", "backstory",
        "personalityTraits", "ideals", "bonds", "flaws", "heightInches", "weightPounds", "portraitFileId", "portraitUrl",
        "createdAt", "updatedAt", "pendingChangeRequests",
    };

    private static readonly HashSet<string> SummaryCoreFields = new(StringComparer.OrdinalIgnoreCase)
    {
        "id", "campaignId", "ownerUserId", "ownerDisplayName", "name", "status", "portraitUrl",
    };

    private static JsonObject WithoutCoreFields(JsonObject fields, HashSet<string> coreFields)
    {
        foreach (var key in fields.Select(p => p.Key).Where(coreFields.Contains).ToList())
        {
            fields.Remove(key);
        }

        return fields;
    }
}
