using OpenTrpg.Core.Domain.Common;
using OpenTrpg.Core.Domain.Resources;

namespace OpenTrpg.Core.Domain.Characters;

public sealed partial class Character : EntityBase
{
    public CharacterProfileEdit PrepareProfile(CharacterProfileEdit edit)
    {
        ArgumentNullException.ThrowIfNull(edit);

        var name = edit.Name is null ? null : NormalizeName(edit.Name);
        var notes = edit.Notes is null ? null : NormalizeText(edit.Notes, Strings.LabelNotes);
        var backstory = edit.Backstory is null ? null : NormalizeText(edit.Backstory, Strings.LabelBackstory);
        if (edit.Money is { } money)
        {
            ValidateMoney(money);
        }

        return edit with
        {
            Name = name,
            Notes = notes,
            Backstory = backstory,
        };
    }

    public void ApplyProfile(CharacterProfileEdit prepared)
    {
        var edit = PrepareProfile(prepared);
        Name = edit.Name ?? Name;
        Notes = edit.Notes ?? Notes;
        Backstory = edit.Backstory ?? Backstory;
        Money = edit.Money ?? Money;
    }

    private static string NormalizeText(string value, string label)
    {
        if (value.Length > TextMaxLength)
        {
            throw DomainException.RuleViolation(string.Format(Strings.LabelsTooLong, label, TextMaxLength));
        }

        return value;
    }
}
