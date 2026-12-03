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
    private static void AddWorldServices(IServiceCollection services)
    {
        services.AddScoped<PartyLoader>();

        services.AddScoped<SendMessageHandler>();
        services.AddScoped<ListMessagesHandler>();
        services.AddScoped<GetUnreadCountHandler>();
        services.AddScoped<MarkMessageReadHandler>();

        services.AddScoped<FileCleanup>();
        services.AddScoped<CampaignFileGuard>();
        services.AddScoped<UploadFileHandler>();
        services.AddScoped<GetFileHandler>();
        services.AddScoped<SetPortraitHandler>();

        services.AddScoped<LoreLoader>();
        services.AddScoped<ListLoreHandler>();
        services.AddScoped<CreateLoreHandler>();
        services.AddScoped<GetLoreHandler>();
        services.AddScoped<UpdateLoreHandler>();
        services.AddScoped<DeleteLoreHandler>();
        services.AddScoped<AddLoreAttachmentHandler>();
        services.AddScoped<DeleteLoreAttachmentHandler>();

        services.AddScoped<MapLoader>();
        services.AddScoped<ListMapsHandler>();
        services.AddScoped<CreateMapHandler>();
        services.AddScoped<GetMapHandler>();
        services.AddScoped<UpdateMapHandler>();
        services.AddScoped<DeleteMapHandler>();
        services.AddScoped<MapEventPublisher>();
        services.AddScoped<GetMapFogHandler>();
        services.AddScoped<PutMapFogHandler>();
        services.AddScoped<DeleteMapFogHandler>();
        services.AddScoped<CreatePinHandler>();
        services.AddScoped<UpdatePinHandler>();
        services.AddScoped<DeletePinHandler>();

        services.AddScoped<LibraryDocumentMapper>();
        services.AddScoped<ListLibraryHandler>();
        services.AddScoped<CreateLibraryDocumentHandler>();
        services.AddScoped<UpdateLibraryDocumentHandler>();
        services.AddScoped<DeleteLibraryDocumentHandler>();
        services.AddScoped<ListCampaignLibraryHandler>();
        services.AddScoped<RecommendDocumentHandler>();
        services.AddScoped<RemoveRecommendationHandler>();

        services.AddScoped<SessionLoader>();
        services.AddScoped<SessionViewBuilder>();
        services.AddScoped<PublicSessionLoader>();
        services.AddScoped<ListSessionsHandler>();
        services.AddScoped<CreateSessionHandler>();
        services.AddScoped<GetSessionHandler>();
        services.AddScoped<UpdateSessionHandler>();
        services.AddScoped<DeleteSessionHandler>();
        services.AddScoped<RespondToSessionHandler>();
        services.AddScoped<SetSessionSummaryHandler>();
        services.AddScoped<StartSessionHandler>();
        services.AddScoped<GetJournalHandler>();
        services.AddScoped<ListMySessionsHandler>();
        services.AddScoped<NotifySessionHandler>();
        services.AddScoped<UpdateCampaignSettingsHandler>();
        services.AddScoped<GetPublicSessionHandler>();
        services.AddScoped<PublicRsvpHandler>();
        services.AddScoped<ReminderProcessor>();

        services.AddScoped<GetLatestReleaseHandler>();
        services.AddScoped<DownloadReleaseHandler>();
        services.AddScoped<ListReleasesHandler>();
        services.AddScoped<PublishReleaseHandler>();
        services.AddScoped<DeleteReleaseHandler>();
        services.AddScoped<GetAdminStatsHandler>();

        services.AddScoped<GetSetupStatusHandler>();
        services.AddScoped<CreateInitialAdminHandler>();
    }
}
