using OpenTrpg.Core.Application.Archive;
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
    public static IServiceCollection AddApplication(this IServiceCollection services)
    {
        services.AddValidatorsFromAssembly(typeof(DependencyInjection).Assembly);

        services.AddScoped<AuthSessionIssuer>();
        services.AddScoped<PasswordTokenIssuer>();

        services.AddScoped<LoginHandler>();
        services.AddSingleton<Activity.ActivityFeed>();
        services.AddScoped<Activity.LogActivityHandler>();
        services.AddScoped<Activity.ListActivityHandler>();
        services.AddScoped<RefreshHandler>();
        services.AddScoped<LogoutHandler>();
        services.AddScoped<ForgotPasswordHandler>();
        services.AddScoped<SetPasswordHandler>();
        services.AddScoped<GetMeHandler>();
        services.AddScoped<UpdateProfileHandler>();

        services.AddScoped<ListUsersHandler>();
        services.AddScoped<CreateUserHandler>();
        services.AddScoped<UpdateUserHandler>();
        services.AddScoped<ResendSetupEmailHandler>();
        services.AddScoped<SearchUsersHandler>();
        services.AddScoped<ExportUsersHandler>();
        services.AddScoped<ImportUsersHandler>();

        services.AddScoped<ListMyCampaignsHandler>();
        services.AddScoped<CreateCampaignHandler>();
        services.AddScoped<GetCampaignHandler>();
        services.AddScoped<UpdateCampaignHandler>();
        services.AddScoped<DeleteCampaignHandler>();
        services.AddScoped<ListMembersHandler>();
        services.AddScoped<InviteMemberHandler>();
        services.AddScoped<ListCampaignInvitationsHandler>();
        services.AddScoped<ListMyInvitationsHandler>();
        services.AddScoped<AcceptInvitationHandler>();
        services.AddScoped<DeclineInvitationHandler>();
        services.AddScoped<CancelInvitationHandler>();
        services.AddScoped<ChangeMemberRoleHandler>();
        services.AddScoped<RemoveMemberHandler>();
        services.AddScoped<LeaveCampaignHandler>();
        services.AddScoped<TransferOwnershipHandler>();

        services.AddScoped<ListSystemsHandler>();

        services.AddScoped<ExportCampaignHandler>();
        services.AddScoped<ImportCampaignHandler>();

        services.AddScoped<ListContentPacksHandler>();
        services.AddScoped<ListCampaignContentPacksHandler>();
        services.AddScoped<SetCampaignContentPacksHandler>();
        services.AddScoped<CatalogScopeContext>();
        services.AddScoped<IContentTextSource, ContentTextSource>();
        services.AddScoped<ImportContentPackHandler>();
        services.AddScoped<DeleteContentPackHandler>();

        services.AddSingleton<ICampaignNotifier, NoopCampaignNotifier>();
        services.AddSingleton<IRequestLanguage, NoRequestLanguage>();
        services.AddSingleton<IContentLanguages, NoContentLanguages>();
        services.AddSingleton<IRealtimeConnections, NoopRealtimeConnections>();

        AddGameplayServices(services);
        AddWorldServices(services);

        return services;
    }
}
