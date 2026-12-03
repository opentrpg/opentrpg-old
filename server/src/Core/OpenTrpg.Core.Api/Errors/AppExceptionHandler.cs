using OpenTrpg.Core.Application.Common;
using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Api.Resources;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace OpenTrpg.Core.Api.Errors;

internal sealed class AppExceptionHandler(IProblemDetailsService problemDetailsService) : IExceptionHandler
{
    public async ValueTask<bool> TryHandleAsync(HttpContext httpContext, Exception exception, CancellationToken cancellationToken)
    {
        AppErrorKind kind;
        IReadOnlyDictionary<string, string[]>? errors = null;
        var detail = exception.Message;
        string? code = null;
        switch (exception)
        {
            case AppException app:
                kind = app.Kind;
                errors = app.Errors;
                code = app.Code;
                break;
            case DomainException domain:
                kind = ToAppErrorKind(domain.Kind);
                code = domain.Code;
                break;
            case BadHttpRequestException bad when bad.StatusCode == StatusCodes.Status400BadRequest:
                kind = AppErrorKind.Validation;
                detail = Strings.ProblemMalformedBodyDetail;
                break;
            case DbUpdateConcurrencyException:
                kind = AppErrorKind.Conflict;
                detail = Strings.ProblemConcurrencyDetail;
                break;
            case DbUpdateException update when IsUniqueViolation(update):
                kind = AppErrorKind.Conflict;
                detail = Strings.ProblemUniqueViolationDetail;
                break;
            default:
                return false;
        }

        var (status, title) = kind switch
        {
            AppErrorKind.Validation => (StatusCodes.Status400BadRequest, Strings.ProblemValidationTitle),
            AppErrorKind.Unauthorized => (StatusCodes.Status401Unauthorized, Strings.ProblemUnauthorizedTitle),
            AppErrorKind.Forbidden => (StatusCodes.Status403Forbidden, Strings.ProblemForbiddenTitle),
            AppErrorKind.NotFound => (StatusCodes.Status404NotFound, Strings.ProblemNotFoundTitle),
            AppErrorKind.Conflict => (StatusCodes.Status409Conflict, Strings.ProblemConflictTitle),
            AppErrorKind.PayloadTooLarge => (StatusCodes.Status413PayloadTooLarge, Strings.ProblemPayloadTooLargeTitle),
            AppErrorKind.PreconditionFailed => (StatusCodes.Status412PreconditionFailed, Strings.ProblemPreconditionFailedTitle),
            _ => (StatusCodes.Status500InternalServerError, Strings.ProblemUnexpectedTitle),
        };

        ProblemDetails problem = errors is not null
            ? new HttpValidationProblemDetails(errors.ToDictionary(e => e.Key, e => e.Value))
            : new ProblemDetails();
        problem.Status = status;
        problem.Title = title;
        problem.Detail = detail;
        if (code is not null)
        {
            problem.Extensions["code"] = code;
        }

        httpContext.Response.StatusCode = status;
        return await problemDetailsService.TryWriteAsync(new ProblemDetailsContext
        {
            HttpContext = httpContext,
            ProblemDetails = problem,
            Exception = exception,
        });
    }

    private static bool IsUniqueViolation(DbUpdateException exception) => exception.InnerException switch
    {
        PostgresException postgres => postgres.SqlState == PostgresErrorCodes.UniqueViolation,
        { } inner when inner.GetType().Name == "SqliteException" => inner.Message.Contains("UNIQUE constraint failed", StringComparison.Ordinal),
        _ => false,
    };

    private static AppErrorKind ToAppErrorKind(DomainErrorKind kind) => kind switch
    {
        DomainErrorKind.Forbidden => AppErrorKind.Forbidden,
        DomainErrorKind.NotFound => AppErrorKind.NotFound,
        DomainErrorKind.Conflict => AppErrorKind.Conflict,
        _ => AppErrorKind.Validation,
    };
}
