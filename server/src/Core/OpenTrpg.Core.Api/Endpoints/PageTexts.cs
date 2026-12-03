using OpenTrpg.Core.Api.Resources;

namespace OpenTrpg.Core.Api.Endpoints;

internal static class PageTexts
{
    public static IReadOnlyDictionary<string, string> Admin() => new Dictionary<string, string>
    {
        ["title"] = Strings.PageAdminTitle,
        ["checking"] = Strings.PageAdminChecking,
        ["email"] = Strings.PageAdminEmail,
        ["name"] = Strings.PageAdminName,
        ["password"] = Strings.PageAdminPassword,
        ["minLength"] = Strings.PageMinLength,
        ["repeatPassword"] = Strings.PageRepeatPassword,
        ["alreadyConfigured"] = Strings.PageAdminAlreadyConfigured,
        ["createFailed"] = Strings.PageAdminCreateFailed,
        ["statusFailed"] = Strings.PageAdminStatusFailed,
        ["emailInvalid"] = Strings.PageAdminEmailInvalid,
        ["nameRequired"] = Strings.PageAdminNameRequired,
        ["passwordTooShort"] = Strings.PagePasswordTooShort,
        ["passwordsDiffer"] = Strings.PagePasswordsDiffer,
        ["created"] = Strings.PageAdminCreated,
        ["connectionFailed"] = Strings.PageConnectionFailed,
    };

    public static IReadOnlyDictionary<string, string> SetPassword() => new Dictionary<string, string>
    {
        ["title"] = Strings.PageSetPasswordTitle,
        ["newPassword"] = Strings.PageSetPasswordNew,
        ["minLength"] = Strings.PageMinLength,
        ["repeatPassword"] = Strings.PageRepeatPassword,
        ["save"] = Strings.PageSetPasswordSave,
        ["linkMissingToken"] = Strings.PageLinkMissingToken,
        ["failed"] = Strings.PageSetPasswordFailed,
        ["passwordTooShort"] = Strings.PagePasswordTooShort,
        ["passwordsDiffer"] = Strings.PagePasswordsDiffer,
        ["saved"] = Strings.PageSetPasswordSaved,
        ["connectionFailed"] = Strings.PageConnectionFailed,
    };

    public static IReadOnlyDictionary<string, string> Session() => new Dictionary<string, string>
    {
        ["title"] = Strings.PageSessionTitle,
        ["loading"] = Strings.PageSessionLoading,
        ["cancelled"] = Strings.PageSessionCancelled,
        ["when"] = Strings.PageSessionWhen,
        ["duration"] = Strings.PageSessionDuration,
        ["where"] = Strings.PageSessionWhere,
        ["notes"] = Strings.PageSessionNotes,
        ["rsvpQuestion"] = Strings.PageSessionRsvpQuestion,
        ["yes"] = Strings.PageSessionYes,
        ["maybe"] = Strings.PageSessionMaybe,
        ["no"] = Strings.PageSessionNo,
        ["heading"] = Strings.PageSessionHeading,
        ["linkMissingToken"] = Strings.PageLinkMissingToken,
        ["linkExpired"] = Strings.PageSessionLinkExpired,
        ["loadFailed"] = Strings.PageSessionLoadFailed,
        ["answerSaved"] = Strings.PageSessionAnswerSaved,
        ["answerFailed"] = Strings.PageSessionAnswerFailed,
        ["connectionFailed"] = Strings.PageConnectionFailed,
    };
}
