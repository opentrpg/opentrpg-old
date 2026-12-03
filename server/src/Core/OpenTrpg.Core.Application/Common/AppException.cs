namespace OpenTrpg.Core.Application.Common;

public enum AppErrorKind
{
    Validation,
    Unauthorized,
    Forbidden,
    NotFound,
    Conflict,
    PayloadTooLarge,

    PreconditionFailed,
}

public sealed class AppException : Exception
{
    private AppException(AppErrorKind kind, string message, IReadOnlyDictionary<string, string[]>? errors, string? code = null)
        : base(message)
    {
        Kind = kind;
        Errors = errors;
        Code = code;
    }

    public AppErrorKind Kind { get; }

    public string? Code { get; }

    public IReadOnlyDictionary<string, string[]>? Errors { get; }

    public static AppException Validation(string field, string message, string? code = null) =>
        new(AppErrorKind.Validation, message, new Dictionary<string, string[]> { [field] = [message] }, code);

    public static AppException Validation(IReadOnlyDictionary<string, string[]> errors) =>
        new(AppErrorKind.Validation, errors.Values.First()[0], errors);

    public static AppException Rejected(string message) => new(AppErrorKind.Validation, message, null);

    public static AppException Unauthorized(string message) => new(AppErrorKind.Unauthorized, message, null);

    public static AppException Forbidden(string message) => new(AppErrorKind.Forbidden, message, null);

    public static AppException NotFound(string message) => new(AppErrorKind.NotFound, message, null);

    public static AppException Conflict(string message, string? code = null) => new(AppErrorKind.Conflict, message, null, code);

    public static AppException PayloadTooLarge(string message) => new(AppErrorKind.PayloadTooLarge, message, null);

    public static AppException PreconditionFailed(string message) => new(AppErrorKind.PreconditionFailed, message, null);
}
