using OpenTrpg.Core.Api.Auth;
using OpenTrpg.Core.Api.Endpoints;
using OpenTrpg.Core.Api.Errors;
using OpenTrpg.Core.Api.Hosting;
using OpenTrpg.Core.Api.Realtime;
using OpenTrpg.Core.Application;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Infrastructure;
using OpenTrpg.Core.Infrastructure.Files;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.Server.Kestrel.Core;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Options;
using OpenTrpg.Systems.Dnd5e.Api;
using Microsoft.AspNetCore.HttpLogging;
using Serilog;

var builder = WebApplication.CreateBuilder(args);

builder.Logging.ClearProviders();
builder.Host.UseSerilog((context, _, logger) => LoggingSetup.Configure(context, logger), preserveStaticLogger: true, writeToProviders: true);

var httpLogging = builder.Configuration.GetValue<bool>("Logging:Http");
if (httpLogging)
{
    builder.Services.AddHttpLogging(options =>
    {
        options.LoggingFields = HttpLoggingFields.RequestPath | HttpLoggingFields.RequestMethod | HttpLoggingFields.RequestQuery
            | HttpLoggingFields.ResponseStatusCode | HttpLoggingFields.RequestBody | HttpLoggingFields.ResponseBody;
        options.MediaTypeOptions.AddText("application/json");
        options.MediaTypeOptions.AddText("application/problem+json");
        options.RequestBodyLogLimit = 64 * 1024;
        options.ResponseBodyLogLimit = 64 * 1024;
        options.CombineLogs = true;
    });
}

builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);
builder.Services.AddDnd5eSystem();

builder.Services.AddSignalR(options =>
{
    options.MaximumReceiveMessageSize = 32 * 1024;
    options.ClientTimeoutInterval = TimeSpan.FromSeconds(60);
    options.KeepAliveInterval = TimeSpan.FromSeconds(15);
    options.EnableDetailedErrors = builder.Environment.IsDevelopment();
});
builder.Services.AddSingleton<CampaignEventLog>();
builder.Services.AddSingleton<SignalRCampaignNotifier>();
builder.Services.Replace(ServiceDescriptor.Singleton<ICampaignNotifier>(sp => sp.GetRequiredService<SignalRCampaignNotifier>()));
builder.Services.AddHttpContextAccessor();
builder.Services.Replace(ServiceDescriptor.Singleton<IRequestLanguage, HttpRequestLanguage>());
builder.Services.Replace(ServiceDescriptor.Singleton<IContentLanguages, HttpContentLanguages>());

builder.Services.AddOptions<RealtimeOptions>()
    .Bind(builder.Configuration.GetSection(RealtimeOptions.SectionName))
    .Validate(o => o.MaxConnectionsPerUser >= 1, "Realtime:MaxConnectionsPerUser must be at least 1.")
    .Validate(o => o.ReplayEvents >= 0 && o.ReplayMinutes >= 0, "Realtime:ReplayEvents and Realtime:ReplayMinutes cannot be negative.")
    .ValidateOnStart();
builder.Services.AddSingleton<ConnectionTracker>();
builder.Services.Replace(ServiceDescriptor.Singleton<IRealtimeConnections>(sp => sp.GetRequiredService<ConnectionTracker>()));

builder.Services.AddAppRateLimiting(builder.Configuration);

builder.Services.AddAppForwardedHeaders();
builder.Services.AddAppResponseCompression();
builder.Services.AddSingleton<IPublicUrlProvider, PublicUrlProvider>();

builder.Services.AddOptions<KestrelServerOptions>().Configure<IOptions<FileStorageOptions>>((kestrel, files) =>
    kestrel.Limits.MaxRequestBodySize = files.Value.MaxUploadMegabytes * 1024L * 1024L + FileEndpoints.MultipartOverheadBytes);
builder.Services.AddOptions<FormOptions>().Configure<IOptions<FileStorageOptions>>((form, files) =>
    form.MultipartBodyLengthLimit = files.Value.MaxUploadMegabytes * 1024L * 1024L + FileEndpoints.MultipartOverheadBytes);

builder.Services.AddDataProtection()
    .SetApplicationName("opentrpg")
    .PersistKeysToFileSystem(new DirectoryInfo(Path.Combine(
        Path.GetFullPath(builder.Configuration["FileStorage:RootPath"] ?? "data/files"), ".dataprotection")));

builder.Services.AddOptions<ReminderOptions>()
    .Bind(builder.Configuration.GetSection(ReminderOptions.SectionName))
    .Validate(o => o.PollSeconds >= 1, "Reminders:PollSeconds must be at least 1.")
    .ValidateOnStart();
builder.Services.AddHostedService<ReminderDispatcher>();

builder.Services.AddProblemDetails();
builder.Services.AddExceptionHandler<AppExceptionHandler>();
builder.Services.AddJwtAuthentication();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddAppSwagger();

builder.Services
    .AddHealthChecks()
    .AddNpgSql(
        builder.Configuration.GetConnectionString(OpenTrpg.Core.Infrastructure.DependencyInjection.DefaultConnectionName)!,
        name: "postgres",
        tags: ["ready"]);

var app = builder.Build();

await app.InitializeAsync();

app.UseForwardedHeaders();
app.UseResponseCompression();

app.UseRequestCorrelation();
app.UseSerilogRequestLogging(options => options.GetLevel = LoggingSetup.RequestLevel);
if (httpLogging)
{
    app.UseHttpLogging();
}

app.UseAppLocalization();
app.UseExceptionHandler();
app.UseStatusCodePages();

app.UseSwagger();
app.UseSwaggerUI();

app.UseStaticFiles();

app.UseAuthentication();
app.UseRateLimiter();
app.UseAuthorization();

app.MapHealthChecks("/health", new HealthCheckOptions { Predicate = _ => false });
app.MapHealthChecks("/health/ready", new HealthCheckOptions { Predicate = check => check.Tags.Contains("ready") });

app.MapAppEndpoints();
app.MapAuthEndpoints();
app.MapSetupEndpoints();
app.MapAdminUserEndpoints();
app.MapAdminReleaseEndpoints();
app.MapAdminContentPackEndpoints();
app.MapUserEndpoints();
app.MapCampaignEndpoints();
app.MapCampaignArchiveEndpoints();
app.MapInvitationEndpoints();
app.MapDnd5eEndpoints();
app.MapSystemEndpoints();
app.MapCharacterEndpoints();
app.MapChangeRequestEndpoints();
app.MapItemEndpoints();
app.MapInventoryEndpoints();
app.MapShopEndpoints();
app.MapFileEndpoints();
app.MapLoreEndpoints();
app.MapMapEndpoints();
app.MapLibraryEndpoints();
app.MapSessionEndpoints();
app.MapPublicSessionEndpoints();
app.MapPageEndpoints();
app.MapPartyStashEndpoints();
app.MapMessageEndpoints();
app.MapActivityEndpoints();
app.MapRestRequestEndpoints();
app.MapRealtimeEndpoints();
app.MapHub<CampaignHub>(CampaignHub.Path).RequireRateLimiting(RateLimitingSetup.HubPolicy);

await app.RunAsync();

public partial class Program;
