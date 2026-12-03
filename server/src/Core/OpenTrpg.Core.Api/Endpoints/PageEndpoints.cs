namespace OpenTrpg.Core.Api.Endpoints;

public static class PageEndpoints
{
    public static IEndpointRouteBuilder MapPageEndpoints(this IEndpointRouteBuilder app)
    {
        app.MapGet("/set-password", (HttpContext context, IWebHostEnvironment environment) =>
            {
                var file = environment.WebRootFileProvider.GetFileInfo("set-password.html");
                if (!file.Exists)
                {
                    return Results.NotFound();
                }

                context.Response.Headers.CacheControl = "no-store";
                context.Response.Headers["Referrer-Policy"] = "no-referrer";
                return Results.Stream(file.CreateReadStream(), "text/html; charset=utf-8");
            })
            .AllowAnonymous()
            .ExcludeFromDescription();

        app.MapGet("/sessions/{id:guid}", (HttpContext context, IWebHostEnvironment environment) =>
            {
                var file = environment.WebRootFileProvider.GetFileInfo("session.html");
                if (!file.Exists)
                {
                    return Results.NotFound();
                }

                context.Response.Headers.CacheControl = "no-store";
                context.Response.Headers["Referrer-Policy"] = "no-referrer";
                return Results.Stream(file.CreateReadStream(), "text/html; charset=utf-8");
            })
            .AllowAnonymous()
            .ExcludeFromDescription();

        app.MapGet("/admin", (HttpContext context, IWebHostEnvironment environment) =>
            {
                var file = environment.WebRootFileProvider.GetFileInfo("admin.html");
                if (!file.Exists)
                {
                    return Results.NotFound();
                }

                context.Response.Headers.CacheControl = "no-store";
                context.Response.Headers["Referrer-Policy"] = "no-referrer";
                return Results.Stream(file.CreateReadStream(), "text/html; charset=utf-8");
            })
            .AllowAnonymous()
            .ExcludeFromDescription();

        return app;
    }
}
