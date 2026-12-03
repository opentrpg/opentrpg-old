using Serilog;
using Serilog.Core;
using Serilog.Events;
using Serilog.Formatting.Compact;

namespace OpenTrpg.Core.Api.Hosting;

public static class LoggingSetup
{
    public const string ApplicationName = "opentrpg-api";

    private const string DevelopmentTemplate =
        "[{Timestamp:HH:mm:ss} {Level:u3}] {Message:lj} {Properties:j}{NewLine}{Exception}";

    public static void Configure(HostBuilderContext context, LoggerConfiguration logger)
    {
        var configuration = context.Configuration;

        logger.MinimumLevel.Is(ResolveDefaultLevel(configuration));
        foreach (var (category, level) in ResolveCategoryLevels(configuration))
        {
            logger.MinimumLevel.Override(category, level);
        }

        logger.ReadFrom.Configuration(configuration);

        logger.Enrich.FromLogContext().Enrich.WithProperty("Application", ApplicationName);

        if (context.HostingEnvironment.IsDevelopment())
        {
            logger.WriteTo.Console(outputTemplate: DevelopmentTemplate);
        }
        else
        {
            logger.WriteTo.Console(new RenderedCompactJsonFormatter());
        }
    }

    public static LogEventLevel ResolveDefaultLevel(IConfiguration configuration) =>
        ParseLevel(configuration["Serilog:MinimumLevel:Default"])
        ?? ParseLevel(configuration["Logging:LogLevel:Default"])
        ?? LogEventLevel.Information;

    public static IReadOnlyDictionary<string, LogEventLevel> ResolveCategoryLevels(IConfiguration configuration)
    {
        var levels = new Dictionary<string, LogEventLevel>(StringComparer.Ordinal);
        foreach (var entry in configuration.GetSection("Logging:LogLevel").GetChildren())
        {
            if (entry.Key != "Default" && ParseLevel(entry.Value) is { } level)
            {
                levels[entry.Key] = level;
            }
        }

        return levels;
    }

    public static LogEventLevel? ParseLevel(string? name) => name?.Trim().ToLowerInvariant() switch
    {
        "trace" or "verbose" => LogEventLevel.Verbose,
        "debug" => LogEventLevel.Debug,
        "information" => LogEventLevel.Information,
        "warning" => LogEventLevel.Warning,
        "error" => LogEventLevel.Error,
        "critical" or "fatal" or "none" => LogEventLevel.Fatal,
        _ => null,
    };

    public static IApplicationBuilder UseRequestCorrelation(this IApplicationBuilder app) =>
        app.Use(async (context, next) =>
        {
            using (Serilog.Context.LogContext.PushProperty("RequestId", context.TraceIdentifier))
            using (Serilog.Context.LogContext.PushProperty("TraceId", System.Diagnostics.Activity.Current?.TraceId.ToString() ?? context.TraceIdentifier))
            {
                await next(context);
            }
        });

    public static LogEventLevel RequestLevel(HttpContext context, double elapsedMs, Exception? exception)
    {
        if (exception is not null || context.Response.StatusCode >= 500)
        {
            return LogEventLevel.Error;
        }

        return context.Request.Path.StartsWithSegments("/health") ? LogEventLevel.Verbose : LogEventLevel.Information;
    }
}
