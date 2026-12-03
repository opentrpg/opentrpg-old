using OpenTrpg.Core.Application.Abstractions;

namespace OpenTrpg.Core.Api.Realtime;

public sealed class CharacterDeltaNotifier(
    SignalRCampaignNotifier inner,
    IEnumerable<ICharacterDeltaSource> sources,
    ILogger<CharacterDeltaNotifier> logger) : ICampaignNotifier
{
    public async Task PublishAsync(CampaignEvent e, CampaignAudience audience, CancellationToken cancellationToken = default)
    {
        if (e is { Type: CampaignEventTypes.CharacterUpdated, CharacterId: { } characterId, Delta: null })
        {
            e = e with { Delta = await DeltaAsync(characterId, cancellationToken) };
        }

        await inner.PublishAsync(e, audience, cancellationToken);
    }

    private async Task<CharacterDelta?> DeltaAsync(Guid characterId, CancellationToken cancellationToken)
    {
        try
        {
            foreach (var source in sources)
            {
                if (await source.TakeAsync(characterId, cancellationToken) is { } delta)
                {
                    return delta;
                }
            }
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            logger.LogWarning(exception, "Could not build the realtime delta of the character {CharacterId}.", characterId);
        }

        return null;
    }
}
