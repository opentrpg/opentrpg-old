namespace OpenTrpg.Core.Application.Systems;

public interface IGameSystem
{
    string Id { get; }

    GameSystemInfo Info { get; }

    ISheetSystem Sheets { get; }

    ICreationSystem Creation { get; }

    IProgressionSystem Progression { get; }

    ICombatSystem Combat { get; }

    IRestSystem Rests { get; }

    ICatalogSystem Catalog { get; }

    IChoiceSystem Choices { get; }

    IPartySystem Party { get; }

    IItemSystem Items { get; }

    ICurrencySystem Currency { get; }

    IChangeRequestSystem ChangeRequests { get; }

    IReadOnlyList<string> RealtimeEventKinds { get; }
}

public sealed record GameSystemInfo(
    string Name,
    string Version,
    IReadOnlyList<AttributionInfo> Attributions,
    IReadOnlyList<SystemDocumentInfo> SystemDocuments)
{
    public IReadOnlyList<string> BaseCatalogSources { get; init; } = [];

    public IReadOnlyList<string> BundledPacks { get; init; } = [];
}

public sealed record AttributionInfo(string Ruleset, string License, string Text);

public sealed record SystemDocumentInfo(string FileName, string Title, string Description);
