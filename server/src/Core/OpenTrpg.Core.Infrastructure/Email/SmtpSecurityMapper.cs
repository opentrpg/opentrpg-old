using MailKit.Security;

namespace OpenTrpg.Core.Infrastructure.Email;

public static class SmtpSecurityMapper
{
    public static SecureSocketOptions ToSecureSocketOptions(SmtpSecurity security, bool useStartTls = false) => security switch
    {
        SmtpSecurity.None => SecureSocketOptions.None,
        SmtpSecurity.StartTls => SecureSocketOptions.StartTls,
        SmtpSecurity.SslOnConnect => SecureSocketOptions.SslOnConnect,
        _ => useStartTls ? SecureSocketOptions.StartTls : SecureSocketOptions.Auto,
    };
}
