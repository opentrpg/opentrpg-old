namespace OpenTrpg.Systems.Dnd5e.Domain.Catalog;

public sealed record PanelEffect
{
    public required string Kind { get; init; }

    public string? Resource { get; init; }

    public int? Amount { get; init; }

    public string? Expr { get; init; }

    public string? Target { get; init; }

    public bool ResetDeathSaves { get; init; }

    public string? From { get; init; }

    public string? To { get; init; }

    public IReadOnlyDictionary<int, int>? Table { get; init; }

    public string? Budget { get; init; }

    public int? MaxSlotLevel { get; init; }

    public string? Label { get; init; }

    public System.Text.Json.Nodes.JsonObject? Localized { get; init; }

    public bool Crit { get; init; }

    public PanelCompare? Compare { get; init; }

    public string? Key { get; init; }

    public int? Rounds { get; init; }

    public IReadOnlyList<string>? Clears { get; init; }

    public string? EndsOn { get; init; }

    public string? Spell { get; init; }

    public string? Dice { get; init; }

    public string? BaseDice { get; init; }

    public string? DicePerLevel { get; init; }

    public int? Cap { get; init; }

    public string? BonusVs { get; init; }

    public IReadOnlyList<PanelStateModifier>? Modifiers { get; init; }
}

public sealed record PanelCompare(string Op, string Value);

public sealed record PanelStateModifier(string Kind, PanelValue Value, Condition? Condition)
{
    public const string AttackBonus = "attackBonus";
    public const string DamageBonus = "damageBonus";

    public static IReadOnlyList<string> Kinds { get; } = [AttackBonus, DamageBonus];
}

public static class PanelKinds
{
    public const string Counter = "counter";
    public const string Boxes = "boxes";
    public const string Pool = "pool";
    public const string Die = "die";
    public const string State = "state";
    public const string Target = "target";
    public const string StoredRolls = "storedRolls";
    public const string HitPointCast = "hitPointCast";
    public const string Action = "action";
    public const string Note = "note";
    public const string List = "list";

    public static IReadOnlyList<string> All { get; } = [Counter, Boxes, Pool, Die, State, Target, StoredRolls, HitPointCast, Action, Note, List];

    public static IReadOnlyList<string> ActionKinds { get; } = ["action", "bonus", "reaction"];

    public static IReadOnlyList<string> Targets { get; } = ["self", "other"];

    public const string EndsOnTurn = "turn";
    public const string EndsOnEncounter = "encounter";
    public const string EndsOnRest = "rest";

    public static IReadOnlyList<string> EndsOn { get; } = [EndsOnTurn, EndsOnEncounter, EndsOnRest];

    public const string Beasts = "beasts";
    public const string RollTables = "rollTables";

    public static IReadOnlyList<string> ListSources { get; } = ["classFeatures", RollTables, "spellbook", Beasts];

    public static IReadOnlyList<string> BeastValues { get; } = ["max-cr", "fly", "swim"];

    public static IReadOnlyList<string> Icons { get; } =
        ["rage", "heal", "shield", "sword", "fist", "wind", "star", "book", "flame", "moon", "eye", "music", "paw", "bolt", "dice", "clock", "target"];

    public static int Group(string kind) => kind switch
    {
        State or Target => 0,
        Boxes or StoredRolls => 2,
        Note or List => 4,
        _ => 1,
    };
}

public static class PanelEffectKinds
{
    public const string Spend = "spend";
    public const string Heal = "heal";
    public const string Convert = "convert";
    public const string RecoverSlots = "recoverSlots";
    public const string Roll = "roll";
    public const string State = "state";
    public const string Concentrate = "concentrate";
    public const string SpendSlotForDice = "spendSlotForDice";
    public const string Counter = "counter";

    public static IReadOnlyList<string> All { get; } = [Spend, Heal, Convert, RecoverSlots, Roll, State, Concentrate, SpendSlotForDice, Counter];

    public static IReadOnlyList<string> CompareOps { get; } = ["<=", "<", ">=", ">", "=="];

    public const string Slot = "slot";
}
