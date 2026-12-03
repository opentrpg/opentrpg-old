using OpenTrpg.Core.Application.Archive;
using System.Globalization;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Auth;
using OpenTrpg.Core.Application.Campaigns;
using OpenTrpg.Core.Application.ChangeRequests;
using OpenTrpg.Core.Application.ContentPacks;
using OpenTrpg.Core.Application.Characters;
using OpenTrpg.Core.Application.Files;
using OpenTrpg.Core.Application.Library;
using OpenTrpg.Core.Application.Lore;
using OpenTrpg.Core.Application.Maps;
using OpenTrpg.Core.Application.Messages;
using OpenTrpg.Core.Application.Party;
using OpenTrpg.Core.Application.Releases;
using OpenTrpg.Core.Application.Sessions;
using OpenTrpg.Core.Application.Setup;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Application.Items;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Domain.Characters;
using FluentValidation;
using Microsoft.Extensions.DependencyInjection;
using OpenTrpg.Core.Domain.Rules;

namespace OpenTrpg.Core.Application;

public static partial class DependencyInjection
{
    private static void AddGameplayServices(IServiceCollection services)
    {
        services.AddSingleton<IDiceRoller>(RandomDiceRoller.Instance);
        services.AddScoped<CharacterLoader>();
        services.AddScoped<CharacterViews>();
        services.AddScoped<CharacterActivation>();
        services.AddScoped<InventoryHooks>();
        services.AddScoped<ListCharactersHandler>();
        services.AddScoped<GetCharacterSummaryHandler>();
        services.AddScoped<CharacterOwnerRules>();
        services.AddScoped<CreateCharacterHandler>();
        services.AddScoped<SetCharacterOwnerHandler>();
        services.AddScoped<GetCharacterHandler>();
        services.AddScoped<UpdateSheetHandler>();
        services.AddScoped<SubmitCharacterHandler>();
        services.AddScoped<ActivateCharacterHandler>();
        services.AddScoped<DeleteCharacterHandler>();

        services.AddScoped<ChangeRequestLoader>();
        services.AddScoped<ListChangeRequestsHandler>();
        services.AddScoped<GetChangeRequestHandler>();
        services.AddScoped<ApproveChangeRequestHandler>();
        services.AddScoped<RejectChangeRequestHandler>();
        services.AddScoped<CancelChangeRequestHandler>();

        services.AddScoped<RestRequestLoader>();
        services.AddScoped<CreateRestRequestHandler>();
        services.AddScoped<CancelRestRequestHandler>();
        services.AddScoped<ListRestRequestsHandler>();
        services.AddScoped<GetRestRequestHandler>();
        services.AddScoped<ApproveRestRequestHandler>();
        services.AddScoped<RejectRestRequestHandler>();

        services.AddScoped<SearchCampaignItemsHandler>();
        services.AddScoped<GetCampaignItemHandler>();
        services.AddScoped<CreateHomebrewItemHandler>();
        services.AddScoped<UpdateHomebrewItemHandler>();
        services.AddScoped<DeleteHomebrewItemHandler>();
        services.AddScoped<InventoryReader>();
        services.AddScoped<InventoryOperations>();
        services.AddScoped<GetInventoryHandler>();
        services.AddScoped<AddInventoryItemHandler>();
        services.AddScoped<UpdateInventoryItemHandler>();
        services.AddScoped<UseInventoryItemHandler>();
        services.AddScoped<RemoveInventoryItemHandler>();
        services.AddScoped<AdjustMoneyHandler>();
        services.AddScoped<ShopLoader>();
        services.AddScoped<TradeLoader>();
        services.AddScoped<ListShopsHandler>();
        services.AddScoped<CreateShopHandler>();
        services.AddScoped<GetShopHandler>();
        services.AddScoped<UpdateShopHandler>();
        services.AddScoped<DeleteShopHandler>();
        services.AddScoped<AddShopItemHandler>();
        services.AddScoped<AddShopItemsBulkHandler>();
        services.AddScoped<UpdateShopItemHandler>();
        services.AddScoped<DeleteShopItemHandler>();
        services.AddScoped<BuyHandler>();
        services.AddScoped<SellHandler>();
        services.AddScoped<ListTransactionsHandler>();
        services.AddScoped<StashSupport>();
        services.AddScoped<GetStashHandler>();
        services.AddScoped<AddStashItemHandler>();
        services.AddScoped<UpdateStashItemHandler>();
        services.AddScoped<DeleteStashItemHandler>();
        services.AddScoped<TakeStashItemHandler>();
        services.AddScoped<ReturnStashItemHandler>();
        services.AddScoped<StashMoneyHandler>();
        services.AddScoped<SplitStashMoneyHandler>();
    }
}
