using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public static partial class SheetRulesPack
{
    public const string Id = "reglas-ejemplo";

    public static string I(string suffix) => $"{Id}-{suffix}";

    public static JsonObject Build() => new()
    {
        ["formatVersion"] = 1,
        ["id"] = Id,
        ["name"] = "Reglas de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(Lookout(), SorcererExtension()),
        ["races"] = new JsonArray(ScaledRace()),
        ["feats"] = new JsonArray(Renouncer(), Elemental()),
        ["optionalRules"] = new JsonArray(new JsonObject
        {
            ["index"] = $"{Id}-dotes-iniciales",
            ["kind"] = "starterFeats",
            ["name"] = "Starter feats",
            ["description"] = new JsonArray("A starter feat at level 1."),
        }),
        ["items"] = new JsonArray(Pistol(), DoubleMace(), Grenade(), Amulet()),
    };

    private static JsonObject Feature(string index, string name, JsonArray modifiers) => new()
    {
        ["index"] = I(index),
        ["name"] = name,
        ["description"] = new JsonArray("Texto de ejemplo."),
        ["modifiers"] = modifiers,
    };

    private static JsonObject Modifier(string kind, JsonNode? value, string? target = null, JsonNode? condition = null, JsonArray? tags = null)
    {
        var modifier = new JsonObject { ["kind"] = kind };
        foreach (var (key, node) in new (string, JsonNode?)[] { ("target", target), ("value", value), ("condition", condition), ("tags", tags) })
        {
            if (node is not null)
            {
                modifier[key] = node;
            }
        }

        return modifier;
    }

    private static JsonObject Lookout()
    {
        var bark = Modifier("ArmorClassFormula", 10, condition: new JsonObject { ["armor"] = "None" });
        bark["abilities"] = new JsonArray("dex", "wis");
        return new JsonObject
        {
            ["index"] = I("vigia"),
            ["name"] = "Vigía de ejemplo",
            ["hitDie"] = 10,
            ["multiclassing"] = new JsonObject(),
            ["savingThrows"] = new JsonArray("str", "con"),
            ["proficiencies"] = new JsonObject { ["armor"] = new JsonArray(), ["weapons"] = new JsonArray("Simple Weapons"), ["tools"] = new JsonArray() },
            ["skillChoices"] = new JsonObject { ["choose"] = 2, ["from"] = new JsonArray("athletics", "perception", "insight") },
            ["startingEquipmentText"] = "Texto de ejemplo.",
            ["saveDc"] = new JsonObject { ["name"] = "CD de ejemplo", ["ability"] = "wis" },
            ["subclassFlavor"] = "Senda",
            ["subclassLevel"] = 3,
            ["description"] = new JsonArray("Clase ficticia."),
            ["levels"] = new JsonArray([new JsonObject
            {
                ["level"] = 1,
                ["features"] = new JsonArray(
                    Feature("piel", "Piel de corteza", new JsonArray(bark)),
                    Feature("aguante", "Aguante", new JsonArray(Modifier("HitPointsMaxBonus", "characterLevel"))),
                    Feature("ojo", "Ojo certero", new JsonArray(Modifier("CriticalRange", 19, "weapon"), Modifier("PassiveBonus", 5, "investigation"))),
                    Feature("forma", "Forma anfibia", new JsonArray(Modifier("AbilityMax", 22, "con"), Modifier("Speed", "walk", "swim"), Modifier("Speed", 20, "fly", tags: new JsonArray("hover", "only-in-water")))),
                    Feature("terquedad", "Terquedad", new JsonArray(Modifier("DeathSaveFailures", 4), Modifier("HitDiceRecovery", null, "all")))),
            }, .. Enumerable.Range(2, 19).Select(level => new JsonObject { ["level"] = level })]),
        };
    }

    private static JsonObject SorcererExtension() => new()
    {
        ["extends"] = "sorcerer",
        ["subclasses"] = new JsonArray(new JsonObject
        {
            ["index"] = I("chispa"),
            ["name"] = "Chispa de ejemplo",
            ["description"] = new JsonArray("Texto de ejemplo."),
            ["levels"] = new JsonArray(new JsonObject
            {
                ["level"] = 1,
                ["features"] = new JsonArray(Feature("chispa-afilada", "Chispa afilada", new JsonArray(
                    Modifier("SpellSaveDcBonus", 1, condition: new JsonObject { ["cantrip"] = true }),
                    Modifier("SpellAttackBonus", 2, "sorcerer"),
                    Modifier("CriticalRange", 19, "spell"))),
                    Feature("golpe", "Golpe poderoso", new JsonArray(Modifier("PowerAttack", 5, "heavy"), Modifier("PowerAttack", 5, "ranged")))),
            }),
        }),
    };

    private static JsonObject ScaledRace() => new()
    {
        ["index"] = I("escamado"),
        ["name"] = "Escamado",
        ["speed"] = 30,
        ["size"] = "Small",
        ["languages"] = new JsonArray("Common"),
        ["grants"] = new JsonObject
        {
            ["resistances"] = new JsonArray("fire"),
            ["immunities"] = new JsonArray("poison"),
            ["conditionImmunities"] = new JsonArray("charmed"),
            ["removeSavingThrows"] = new JsonObject { ["choose"] = 1, ["from"] = new JsonArray("str") },
            ["naturalWeapons"] = new JsonArray(new JsonObject
            {
                ["name"] = "Garras de ejemplo",
                ["damage"] = "1d4",
                ["damageByCharacterLevel"] = new JsonObject { ["5"] = "1d6" },
                ["damageType"] = "slashing",
                ["finesse"] = true,
            }),
        },
    };

    private static JsonObject Renouncer() => new()
    {
        ["index"] = I("renuncia"),
        ["name"] = "Renuncia de ejemplo",
        ["starter"] = true,
        ["description"] = new JsonArray("Dote ficticia."),
        ["grants"] = new JsonObject
        {
            ["resistances"] = new JsonArray("cold"),
            ["removeSavingThrows"] = new JsonObject { ["choose"] = 1, ["from"] = new JsonArray("str", "con") },
            ["skillChoicesDelta"] = -1,
        },
    };

    private static JsonObject Elemental() => new()
    {
        ["index"] = I("elemental"),
        ["name"] = "Aguante elemental",
        ["description"] = new JsonArray("Dote ficticia."),
        ["choices"] = new JsonArray(new JsonObject
        {
            ["key"] = "elemento",
            ["name"] = "Elemento",
            ["kind"] = "Resistance",
            ["choose"] = 1,
            ["from"] = new JsonArray("cold", "fire", "lightning"),
        }),
    };

    private static JsonObject Pistol() => new()
    {
        ["index"] = I("pistola"),
        ["name"] = "Pistola de ejemplo",
        ["costCp"] = 10000,
        ["weightLb"] = 3,
        ["description"] = new JsonArray("Arma de fuego ficticia."),
        ["weapon"] = new JsonObject
        {
            ["category"] = "martial",
            ["range"] = "ranged",
            ["damage"] = "1d8",
            ["damageType"] = "piercing",
            ["rangeNormal"] = 30,
            ["rangeLong"] = 90,
            ["requires"] = new JsonObject { ["dex"] = 16 },
        },
        ["firearm"] = new JsonObject { ["misfire"] = 1, ["era"] = "Renaissance" },
    };

    private static JsonObject DoubleMace() => new()
    {
        ["index"] = I("maza-doble"),
        ["name"] = "Maza doble de ejemplo",
        ["costCp"] = 3000,
        ["weightLb"] = 8,
        ["description"] = new JsonArray("Arma ficticia."),
        ["weapon"] = new JsonObject
        {
            ["category"] = "exotic",
            ["range"] = "melee",
            ["damage"] = "1d8",
            ["damageType"] = "bludgeoning",
            ["properties"] = new JsonArray("heavy"),
            ["alternate"] = new JsonObject { ["name"] = "Maza doble (mango)", ["damage"] = "1d4", ["properties"] = new JsonArray("light") },
        },
    };
}
