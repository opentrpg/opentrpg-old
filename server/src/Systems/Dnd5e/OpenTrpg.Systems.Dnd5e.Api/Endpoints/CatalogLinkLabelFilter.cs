using System.Text.Json;
using System.Text.Json.Nodes;
using Microsoft.AspNetCore.Http.HttpResults;
using HttpJsonOptions = Microsoft.AspNetCore.Http.Json.JsonOptions;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using OpenTrpg.Systems.Dnd5e.Application.Catalog;
using OpenTrpg.Systems.Dnd5e.Domain.Catalog;

namespace OpenTrpg.Systems.Dnd5e.Api.Endpoints;

internal sealed class CatalogLinkLabelFilter : IEndpointFilter
{
    private const string OriginalKey = "original";

    private sealed record Slot(JsonNode Parent, string? Key, int Position, CatalogLinkText Text);

    public async ValueTask<object?> InvokeAsync(EndpointFilterInvocationContext context, EndpointFilterDelegate next)
    {
        var result = await next(context);
        if (Body(result) is not { } body)
        {
            return result;
        }

        var services = context.HttpContext.RequestServices;
        var options = services.GetRequiredService<IOptions<HttpJsonOptions>>().Value.SerializerOptions;
        if (JsonSerializer.SerializeToNode(body.Value, body.Type, options) is not { } node)
        {
            return result;
        }

        var slots = new List<Slot>();
        Collect(node, slots, null);
        if (slots.Count == 0)
        {
            return result;
        }

        var labelled = await services.GetRequiredService<CatalogLinkLabels>()
            .LabelAsync(slots.Select(s => s.Text).ToList(), context.HttpContext.RequestAborted);
        for (var i = 0; i < slots.Count; i++)
        {
            var slot = slots[i];
            if (slot.Parent is JsonObject parent)
            {
                parent[slot.Key!] = labelled[i];
            }
            else
            {
                slot.Parent.AsArray()[slot.Position] = labelled[i];
            }
        }

        return TypedResults.Json(node, options, statusCode: body.Status);
    }

    private static (object Value, Type Type, int Status)? Body(object? result)
    {
        while (result is INestedHttpResult nested)
        {
            result = nested.Result;
        }

        if (result is IResult)
        {
            if (result is not IValueHttpResult { Value: { } value } || value is ProblemDetails || result is IContentTypeHttpResult { ContentType: not null })
            {
                return null;
            }

            var type = result.GetType() is { IsGenericType: true } generic && generic.GetGenericArguments() is [var declared] ? declared : value.GetType();
            return (value, type, (result as IStatusCodeHttpResult)?.StatusCode ?? StatusCodes.Status200OK);
        }

        return result is null or string or Stream or byte[] ? null : (result, result.GetType(), StatusCodes.Status200OK);
    }

    private static void Collect(JsonNode node, List<Slot> slots, string? originalLanguage)
    {
        switch (node)
        {
            case JsonObject obj:
                foreach (var (key, child) in obj)
                {
                    var language = key == OriginalKey && child is JsonObject original && original["language"] is JsonValue code && code.TryGetValue<string>(out var value)
                        ? value
                        : originalLanguage;
                    Visit(child, obj, key, 0, slots, language);
                }

                break;
            case JsonArray array:
                for (var i = 0; i < array.Count; i++)
                {
                    Visit(array[i], array, null, i, slots, originalLanguage);
                }

                break;
        }
    }

    private static void Visit(JsonNode? child, JsonNode parent, string? key, int position, List<Slot> slots, string? originalLanguage)
    {
        if (child is JsonValue value && value.TryGetValue<string>(out var text))
        {
            if (CatalogLinks.Labelless(text).Any())
            {
                slots.Add(new Slot(parent, key, position, new CatalogLinkText(text, originalLanguage)));
            }
        }
        else if (child is not null)
        {
            Collect(child, slots, originalLanguage);
        }
    }
}
