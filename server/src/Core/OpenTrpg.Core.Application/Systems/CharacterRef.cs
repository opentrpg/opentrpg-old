using System.Text.Json.Nodes;
using OpenTrpg.Core.Domain.Characters;

namespace OpenTrpg.Core.Application.Systems;

public sealed class CharacterRef(Character character, object? system = null)
{
    public Character Character { get; } = character;

    public object? System { get; set; } = system;

    public Guid Id => Character.Id;

    public Guid CampaignId => Character.CampaignId;
}

public abstract class SystemSheet
{
}

public sealed record RosterLine(JsonObject Fields);

public sealed record SheetSchema(
    IReadOnlyList<string> EditableFields,
    IReadOnlyList<string> OverridableFields,
    IReadOnlyList<string> OverridablePrefixes);
