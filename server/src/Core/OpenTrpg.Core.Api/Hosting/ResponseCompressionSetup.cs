using System.IO.Compression;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.Extensions.Options;

namespace OpenTrpg.Core.Api.Hosting;

public static class ResponseCompressionSetup
{
    public static IServiceCollection AddAppResponseCompression(this IServiceCollection services)
    {
        services.AddSingleton<IResponseCompressionProvider, AppResponseCompressionProvider>();
        services.Configure<GzipCompressionProviderOptions>(options => options.Level = CompressionLevel.Fastest);
        services.AddResponseCompression(options =>
        {
            options.EnableForHttps = true;
            options.Providers.Add<GzipCompressionProvider>();
            options.MimeTypes = ["application/json", "application/problem+json"];
        });

        return services;
    }

    public static TBuilder WithoutResponseCompression<TBuilder>(this TBuilder builder)
        where TBuilder : IEndpointConventionBuilder =>
        builder.WithMetadata(new NoResponseCompression());
}

public sealed class NoResponseCompression;

public sealed class AppResponseCompressionProvider(IServiceProvider services, IOptions<ResponseCompressionOptions> options)
    : ResponseCompressionProvider(services, options)
{
    public override bool ShouldCompressResponse(HttpContext context) =>
        context.GetEndpoint()?.Metadata.GetMetadata<NoResponseCompression>() is null
        && base.ShouldCompressResponse(context);
}
