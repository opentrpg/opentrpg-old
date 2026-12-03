using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Systems.Dnd5e.Application;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Application.Resources;

namespace OpenTrpg.Systems.Dnd5e.Application;

public sealed class Dnd5eSystem(IServiceProvider services) : IGameSystem
{
    public const string SystemId = "dnd5e";

    public const string Name = "Dungeons & Dragons 5e (SRD 5.1)";

    public const string SrdVersion = "5.1";

    public const string SrdLicense = "CC-BY-4.0";

    public const string SrdRuleset = "srd-5.1";

    public const string SrdAttributionText =
        "This work includes material taken from the System Reference Document 5.1 (“SRD 5.1”) by Wizards of the Coast LLC "
        + "and available at https://dnd.wizards.com/resources/systems-reference-document. The SRD 5.1 is licensed under the "
        + "Creative Commons Attribution 4.0 International License available at https://creativecommons.org/licenses/by/4.0/legalcode.";

    public const string SrdFileName = "SRD_CC_v5.1.pdf";

    public const string SrdTitle = "SRD 5.1 (Systems Reference Document)";

    public static string SrdDescription => Strings.Dnd5eSrdDescription;

    public static GameSystemInfo SystemInfo => new(
        Name,
        SrdVersion,
        [new AttributionInfo(SrdRuleset, SrdLicense, SrdAttributionText)],
        [new SystemDocumentInfo(SrdFileName, SrdTitle, SrdDescription)])
    {
        BaseCatalogSources = [Dnd5eCatalogSources.Srd],
    };

    public string Id => SystemId;

    public GameSystemInfo Info => SystemInfo;

    public ISheetSystem Sheets => services.GetRequiredService<Dnd5eSheetSystem>();

    public ICreationSystem Creation => services.GetRequiredService<Dnd5eCreationSystem>();

    public IProgressionSystem Progression => services.GetRequiredService<Dnd5eProgressionSystem>();

    public ICombatSystem Combat => services.GetRequiredService<Dnd5eCombatSystem>();

    public IRestSystem Rests => services.GetRequiredService<Dnd5eRestSystem>();

    public ICatalogSystem Catalog => services.GetRequiredService<IDnd5eCatalogSystem>();

    public IChoiceSystem Choices => services.GetRequiredService<Dnd5eChoiceSystem>();

    public IPartySystem Party => services.GetRequiredService<Dnd5ePartySystem>();

    public IItemSystem Items => services.GetRequiredService<Dnd5eItemSystem>();

    public ICurrencySystem Currency { get; } = new Dnd5eCurrencySystem();

    public IChangeRequestSystem ChangeRequests => services.GetRequiredService<Dnd5eChangeRequestSystem>();

    public IReadOnlyList<string> RealtimeEventKinds => Dnd5eEventTypes.All;

    public IReadOnlyList<ConditionAtomInfo> DescribeConditions() =>
        [.. ConditionAtoms.All.Select(a => new ConditionAtomInfo(
            a.Key,
            a.Label(),
            a.Scope.ToString(),
            a.Values is { } values ? [.. values().Select(v => new ConditionValueInfo(v.Key, v.Label))] : null))];
}

public interface IDnd5eCatalogSystem : ICatalogSystem
{
    Task<bool> ImportBasePackAsync(CancellationToken cancellationToken = default);
}

public sealed class Dnd5eCurrencySystem : ICurrencySystem
{
    public IReadOnlyList<Denomination> Denominations =>
    [
        new("pc", Strings.Dnd5eCurrencyCopper, 1),
        new("pp", Strings.Dnd5eCurrencySilver, 10),
        new("pe", Strings.Dnd5eCurrencyElectrum, 50),
        new("po", Strings.Dnd5eCurrencyGold, 100),
        new("ppt", Strings.Dnd5eCurrencyPlatinum, 1000),
    ];

    public string Noun => Strings.Dnd5eCurrencyNoun;

    public string Format(long amount) => string.Format(Strings.Dnd5eCurrencyAmount, amount);
}
