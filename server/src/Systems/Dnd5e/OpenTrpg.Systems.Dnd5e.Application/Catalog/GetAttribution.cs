using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application;
using OpenTrpg.Systems.Dnd5e.Application;

namespace OpenTrpg.Systems.Dnd5e.Application.Catalog;

public sealed class GetAttributionHandler(IGameSystemRegistry systems)
{
    public AttributionDto Handle()
    {
        var attribution = systems.Default.Info.Attributions[0];
        return new(attribution.Ruleset, attribution.License, attribution.Text);
    }
}
