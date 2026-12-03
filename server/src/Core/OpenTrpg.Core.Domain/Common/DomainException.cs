namespace OpenTrpg.Core.Domain.Common;

public enum DomainErrorKind
{
    RuleViolation,

    Forbidden,

    NotFound,

    Conflict,
}

public sealed class DomainException : Exception
{
    private DomainException(DomainErrorKind kind, string message, string? code = null)
        : base(message)
    {
        Kind = kind;
        Code = code;
    }

    public DomainErrorKind Kind { get; }

    public string? Code { get; }

    public static DomainException RuleViolation(string message) => new(DomainErrorKind.RuleViolation, message);

    public static DomainException Forbidden(string message) => new(DomainErrorKind.Forbidden, message);

    public static DomainException NotFound(string message) => new(DomainErrorKind.NotFound, message);

    public static DomainException Conflict(string message, string? code = null) => new(DomainErrorKind.Conflict, message, code);
}
