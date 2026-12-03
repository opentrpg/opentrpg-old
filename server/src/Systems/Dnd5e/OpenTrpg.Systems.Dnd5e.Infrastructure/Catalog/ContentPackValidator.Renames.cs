using OpenTrpg.Core.Application.Systems;
using OpenTrpg.Core.Domain.Catalog;
using OpenTrpg.Systems.Dnd5e.Infrastructure.Resources;

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;

internal sealed partial class ContentPackValidator
{
    public Dictionary<string, Dictionary<string, ContentPackElement>> Elements { get; private set; } = ContentPackElements.Empty();

    public IReadOnlyList<PackRenameRef> Renames { get; private set; } = [];

    private void RenamesOf(PackJson pack)
    {
        Elements = PackElements.Of(pack);
        var renames = new List<PackRenameRef>();
        ForEach("renames", pack.Renames, (path, rename) =>
        {
            var type = rename.Type?.Trim() ?? string.Empty;
            var from = rename.From?.Trim() ?? string.Empty;
            var to = rename.To?.Trim() ?? string.Empty;
            var valid = true;
            if (type.Length == 0 || !PackElements.Types.Contains(type))
            {
                AddError($"{path}.type", type.Length == 0 ? Strings.PackRequiredField : string.Format(Strings.PackRenameTypeUnknown, type, string.Join(", ", PackElements.Types)));
                valid = false;
            }

            if (from.Length == 0)
            {
                AddError($"{path}.from", Strings.PackRequiredField);
                valid = false;
            }
            else if (valid && ContentPackElements.Find(Elements, type, from) is not null)
            {
                AddError($"{path}.from", string.Format(Strings.PackRenameFromStillInPack, from));
                valid = false;
            }
            else if (renames.Any(r => r.Type == type && r.From == from))
            {
                AddError($"{path}.from", string.Format(Strings.PackRenameDuplicate, from));
                valid = false;
            }

            if (to.Length == 0)
            {
                AddError($"{path}.to", Strings.PackRequiredField);
                valid = false;
            }
            else if (valid && ContentPackElements.Find(Elements, type, to) is null)
            {
                AddError($"{path}.to", string.Format(Strings.PackRenameToMissing, to, type));
                valid = false;
            }

            if (valid)
            {
                renames.Add(new PackRenameRef(type, from, to));
            }
        });
        Renames = renames;
    }
}
