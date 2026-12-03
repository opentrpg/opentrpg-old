namespace OpenTrpg.Core.Domain.Characters;

public static class ChangeRequestTypes
{
    public const int MaxLength = 16;

    public const string Activate = "Activate";
    public const string AddItem = "AddItem";
    public const string RemoveItem = "RemoveItem";
    public const string CustomItem = "CustomItem";
    public const string AdjustMoney = "AdjustMoney";
    public const string Other = "Other";

    public static IReadOnlyList<string> Core { get; } = [Activate, AddItem, RemoveItem, CustomItem, AdjustMoney, Other];
}
