using OpenTrpg.Core.Domain.Characters;
using OpenTrpg.Systems.Dnd5e.Domain.Characters;
namespace OpenTrpg.Systems.Dnd5e.Domain.Characters;

public static class Dnd5eChangeRequestTypes
{
    public const string EditSheet = "EditSheet";

    public const string Companion = "Companion";

    public const string ItemEnhancement = "ItemEnhancement";

    public const string RetrainChoice = "RetrainChoice";

    public static IReadOnlyList<string> All { get; } = [EditSheet, Companion, ItemEnhancement, RetrainChoice];
}
