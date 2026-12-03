using System.Globalization;
using System.Security.Claims;
using System.Threading.RateLimiting;
using OpenTrpg.Core.Api.Resources;
using OpenTrpg.Core.Domain.Users;
using OpenTrpg.Core.Infrastructure.Auth;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Options;

namespace OpenTrpg.Core.Api.Hosting;

public sealed class FixedWindowLimit
{
    public int PermitLimit { get; set; }

    public int WindowSeconds { get; set; } = 60;

    public FixedWindowRateLimiterOptions ToLimiterOptions() => new()
    {
        PermitLimit = PermitLimit,
        Window = TimeSpan.FromSeconds(WindowSeconds),
        QueueLimit = 0,
        AutoReplenishment = true,
    };
}

public sealed class RateLimitOptions
{
    public const string SectionName = "RateLimits";

    public FixedWindowLimit Hub { get; set; } = new() { PermitLimit = 30 };

    public FixedWindowLimit Login { get; set; } = new() { PermitLimit = 10 };

    public FixedWindowLimit LoginAccount { get; set; } = new() { PermitLimit = 10 };

    public IEnumerable<FixedWindowLimit> All => [Hub, Login, LoginAccount];
}

public static class RateLimitingSetup
{
    public const string HubPolicy = "hub";

    public const string LoginPolicy = "login";

    private const string ConnectionIdQueryParameter = "id";

    public static IServiceCollection AddAppRateLimiting(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<RateLimitOptions>()
            .Bind(configuration.GetSection(RateLimitOptions.SectionName))
            .Validate(o => o.All.All(l => l.PermitLimit >= 1 && l.WindowSeconds >= 1), "RateLimits: every PermitLimit and WindowSeconds must be at least 1.")
            .ValidateOnStart();
        services.AddSingleton<LoginAccountRateLimiter>();

        services.AddRateLimiter(options =>
        {
            options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;
            options.OnRejected = (context, _) => WriteTooManyRequestsAsync(context.HttpContext, context.Lease);

            options.AddPolicy(HubPolicy, context =>
            {
                if (IsEstablishedConnectionTraffic(context))
                {
                    return RateLimitPartition.GetNoLimiter("hub:established");
                }

                var limit = Limits(context).Hub;
                return RateLimitPartition.GetFixedWindowLimiter($"hub:{UserOrIp(context)}", _ => limit.ToLimiterOptions());
            });

            options.AddPolicy(LoginPolicy, context =>
            {
                var limit = Limits(context).Login;
                return RateLimitPartition.GetFixedWindowLimiter($"login:{Ip(context)}", _ => limit.ToLimiterOptions());
            });
        });

        return services;
    }

    public static async ValueTask WriteTooManyRequestsAsync(HttpContext httpContext, RateLimitLease lease)
    {
        httpContext.Response.StatusCode = StatusCodes.Status429TooManyRequests;
        if (lease.TryGetMetadata(MetadataName.RetryAfter, out var retryAfter))
        {
            httpContext.Response.Headers.RetryAfter = ((int)Math.Ceiling(retryAfter.TotalSeconds)).ToString(CultureInfo.InvariantCulture);
        }

        var problems = httpContext.RequestServices.GetRequiredService<IProblemDetailsService>();
        await problems.WriteAsync(new ProblemDetailsContext
        {
            HttpContext = httpContext,
            ProblemDetails = new ProblemDetails
            {
                Status = StatusCodes.Status429TooManyRequests,
                Title = Strings.RateLimitTitle,
                Detail = Strings.RateLimitDetail,
            },
        });
    }

    private static RateLimitOptions Limits(HttpContext context) =>
        context.RequestServices.GetRequiredService<IOptions<RateLimitOptions>>().Value;

    private static bool IsEstablishedConnectionTraffic(HttpContext context)
    {
        var request = context.Request;
        if (!request.Query.ContainsKey(ConnectionIdQueryParameter) || context.WebSockets.IsWebSocketRequest)
        {
            return false;
        }

        var isEventStream = HttpMethods.IsGet(request.Method)
            && request.Headers.Accept.Any(a => a?.Contains("text/event-stream", StringComparison.OrdinalIgnoreCase) == true);
        return !isEventStream;
    }

    private static string UserOrIp(HttpContext context) =>
        context.User.FindFirstValue(JwtClaimTypes.Subject) is { Length: > 0 } userId ? $"user:{userId}" : $"ip:{Ip(context)}";

    private static string Ip(HttpContext context) => context.Connection.RemoteIpAddress?.ToString() ?? "unknown";
}

public sealed class LoginAccountRateLimiter : IDisposable
{
    private const int MaxKeyLength = 320;

    private readonly PartitionedRateLimiter<string> _limiter;

    public LoginAccountRateLimiter(IOptions<RateLimitOptions> options)
    {
        var limit = options.Value.LoginAccount;
        _limiter = PartitionedRateLimiter.Create<string, string>(key =>
            RateLimitPartition.GetFixedWindowLimiter(key, _ => limit.ToLimiterOptions()));
    }

    public RateLimitLease Acquire(string? email)
    {
        var key = User.NormalizeEmail(email ?? string.Empty);
        return _limiter.AttemptAcquire(key.Length > MaxKeyLength ? key[..MaxKeyLength] : key);
    }

    public void Dispose() => _limiter.Dispose();
}

internal sealed class LoginAccountRateLimitFilter(LoginAccountRateLimiter limiter) : IEndpointFilter
{
    public async ValueTask<object?> InvokeAsync(EndpointFilterInvocationContext context, EndpointFilterDelegate next)
    {
        var request = context.Arguments.OfType<OpenTrpg.Core.Application.Auth.LoginRequest>().FirstOrDefault();
        if (request is null)
        {
            return await next(context);
        }

        using var lease = limiter.Acquire(request.Email);
        if (!lease.IsAcquired)
        {
            await RateLimitingSetup.WriteTooManyRequestsAsync(context.HttpContext, lease);
            return Results.Empty;
        }

        return await next(context);
    }
}
