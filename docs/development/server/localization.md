# Server localization

- User-facing text (validation messages, errors, emails, seeded display text) lives in
  `Resources/Strings.resx` of each project: English, the neutral culture and source of truth,
  plus `Strings.es.resx` with the Spanish translation.
- `Directory.Build.targets` turns every `Resources/Strings.resx` into a strongly typed internal
  class `<RootNamespace>.Resources.Strings`. Code reads `Strings.Key`, and
  `string.Format(Strings.Key, args)` for templates. The Domain uses the same mechanism without any
  package dependency.
- The UI culture comes only from `Accept-Language` (`en` or `es`, parent cultures accepted),
  falling back to English. The formatting culture is not changed, so numbers keep the format they
  had.
- Text read per request must be read when the message is built: FluentValidation messages use the
  `WithMessage(_ => ...)` overload, never a string fixed when the validator is created, and no
  message is kept in a `static readonly` field.
- Keys are `<Area><Element>` in PascalCase. Every key is used (`Strings.Key`) by its project and
  both files hold the same keys; a test checks both, and that fixed files keep no loose text.
- FluentValidation's own messages follow the request UI culture too (no fixed language manager
  culture).
- The server pages (`/admin`, `/set-password`, `/sessions/{id}`) are templates in `wwwroot`:
  `{{name}}` placeholders get HTML-encoded catalog text and the script reads its texts from the
  `/*texts*/{}` object, both filled per request from the browser's `Accept-Language`
  (`Endpoints/PageTexts.cs` maps each name to a `Strings` key).
- Every user stores a preferred language (`Users.PreferredLanguage`), taken from `Accept-Language`
  on initial setup, set-password, login and profile updates, and only when the header named a
  supported language. Mails render in the recipient's language; without one, in the request
  language, and outside a request (reminders) in English.
