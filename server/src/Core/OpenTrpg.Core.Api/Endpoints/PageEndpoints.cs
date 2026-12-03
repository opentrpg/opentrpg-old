namespace OpenTrpg.Core.Api.Endpoints;

public static class PageEndpoints
{
    public static IEndpointRouteBuilder MapPageEndpoints(this IEndpointRouteBuilder app)
    {
        Map(app, "/set-password", "set-password.html", PageTexts.SetPassword);
        Map(app, "/sessions/{id:guid}", "session.html", PageTexts.Session);
        Map(app, "/admin", "admin.html", PageTexts.Admin);
        return app;
    }

    private static void Map(IEndpointRouteBuilder app, string route, string fileName, Func<IReadOnlyDictionary<string, string>> texts) =>
        app.MapGet(route, (HttpContext context, IWebHostEnvironment environment) =>
                PageRenderer.Render(context, environment, fileName, texts()))
            .AllowAnonymous()
            .ExcludeFromDescription();
}
