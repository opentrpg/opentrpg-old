using System.Net.Http.Json;
using OpenTrpg.Core.Domain.Sessions;
using Microsoft.EntityFrameworkCore;

namespace OpenTrpg.Core.Api.Tests.Sessions;

internal static class RsvpTestExtensions
{
    public static Task<HttpResponseMessage> RespondRawAsync(this SignedInUser user, Guid sessionId, string status, string? comment = null) =>
        user.Client.PutAsJsonAsync($"/api/v1/sessions/{sessionId}/rsvp", new { status, comment });
}
