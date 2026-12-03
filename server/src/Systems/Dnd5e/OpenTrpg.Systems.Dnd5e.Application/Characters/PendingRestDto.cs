using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Application.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;

namespace OpenTrpg.Systems.Dnd5e.Application.Characters;

public sealed record PendingRestDto(Guid Id, string Kind, IReadOnlyDictionary<string, int> HitDice, DateTimeOffset RequestedAt)
{
    public IReadOnlyList<PendingRestReplacementDto> Replacements { get; init; } = [];

    public static PendingRestDto From(RestRequest request) =>
        new(request.Id, request.Kind, Dnd5eRestPayload.HitDice(request), request.RequestedAt)
        {
            Replacements = Dnd5eRestPayload.Replacements(request).Select(PendingRestReplacementDto.From).ToList(),
        };
}
