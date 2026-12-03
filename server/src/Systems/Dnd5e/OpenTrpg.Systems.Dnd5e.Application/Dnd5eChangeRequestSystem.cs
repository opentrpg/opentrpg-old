using System.Text.Json;
using System.Text.Json.Nodes;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eChangeRequestSystem(
    Dnd5eCharacterParts parts,
    Dnd5eSheetSystem sheet,
    CompanionPlanner companions,
    Items.SetItemEnhancementsHandler enhancements,
    RetrainingHandler retraining) : IChangeRequestSystem
{
    public IReadOnlyList<string> Types => Dnd5eChangeRequestTypes.All;

    public string? TypeLabel(string type) => type switch
    {
        Dnd5eChangeRequestTypes.EditSheet => Strings.Dnd5eChangeRequestTypeEditSheet,
        Dnd5eChangeRequestTypes.Companion => Strings.Dnd5eChangeRequestTypeCompanion,
        Dnd5eChangeRequestTypes.ItemEnhancement => Strings.Dnd5eChangeRequestTypeItemEnhancement,
        Dnd5eChangeRequestTypes.RetrainChoice => Strings.Dnd5eChangeRequestTypeRetrainChoice,
        _ => null,
    };

    public async Task<JsonObject?> SnapshotAsync(CharacterRef character, string type, JsonElement payload, CancellationToken cancellationToken = default) =>
        type == Dnd5eChangeRequestTypes.EditSheet ? await sheet.SnapshotAsync(character, payload, cancellationToken) : null;

    public async Task ApplyAsync(CharacterRef character, string type, JsonElement payload, DateTimeOffset now, CancellationToken cancellationToken = default)
    {
        switch (type)
        {
            case Dnd5eChangeRequestTypes.EditSheet:
                var patch = await sheet.ParseAsync(payload, cancellationToken, errorField: "payload");
                await sheet.ApplyAsync(character, patch, keepSpellPreparation: true, now, cancellationToken);
                break;
            case Dnd5eChangeRequestTypes.Companion:
                var loaded = await parts.LoadAsync(character, cancellationToken);
                await companions.ApplyApprovedAsync(loaded, payload.GetRawText(), now, cancellationToken);
                break;
            case Dnd5eChangeRequestTypes.ItemEnhancement:
                await enhancements.ApplyApprovedAsync(await parts.LoadAsync(character, cancellationToken), payload.GetRawText(), now, cancellationToken);
                break;
            case Dnd5eChangeRequestTypes.RetrainChoice:
                await retraining.ApplyApprovedAsync(await parts.LoadAsync(character, cancellationToken), payload.GetRawText(), now, cancellationToken);
                break;
            default:
                throw AppException.Conflict(Strings.Dnd5eChangeRequestUnsupported);
        }
    }
}
