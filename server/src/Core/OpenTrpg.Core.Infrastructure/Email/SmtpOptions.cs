namespace OpenTrpg.Core.Infrastructure.Email;

public enum SmtpSecurity
{
    Auto,

    None,

    StartTls,

    SslOnConnect,
}

public sealed class SmtpOptions
{
    public const string SectionName = "Smtp";

    public string Host { get; set; } = "localhost";

    public int Port { get; set; } = 1025;

    public SmtpSecurity Security { get; set; } = SmtpSecurity.Auto;

    public bool UseStartTls { get; set; }

    public bool CheckCertificateRevocation { get; set; }

    public string? Username { get; set; }

    public string? Password { get; set; }

    public string FromAddress { get; set; } = "noreply@example.com";

    public string FromName { get; set; } = "OpenTRPG";
}
