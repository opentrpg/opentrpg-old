using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.Entities;

public partial class EntityEndpointsTests
{
    private const string PackId = "vehiculos-ejemplo";

    private const string Subclass = "vehiculos-ejemplo-mecanica";

    private const string Vehicle = "vehiculos-ejemplo-coloso";

    private const string Form = "vehiculos-ejemplo-forma";

    private const string CatForm = "vehiculos-ejemplo-forma-gato";

    private static JsonObject VehicleRule() => new()
    {
        ["key"] = Vehicle,
        ["kind"] = "vehicle",
        ["name"] = "Coloso de ejemplo",
        ["localized"] = new JsonObject { ["es"] = new JsonObject { ["name"] = "Coloso traducido" } },
        ["types"] = new JsonArray("construct"),
        ["statBlock"] = new JsonObject
        {
            ["size"] = "Large",
            ["armorClass"] = "13+owner:mod:int",
            ["hitPoints"] = "10*owner:classLevel",
            ["speed"] = new JsonObject { ["walk"] = 35 },
            ["abilities"] = new JsonObject { ["str"] = 17, ["dex"] = 17, ["con"] = 18 },
            ["damageImmunities"] = new JsonArray("poison", "psychic"),
            ["conditionImmunities"] = new JsonArray("charmed", "poisoned"),
            ["senses"] = new JsonObject { ["blindsight"] = 120 },
            ["attacks"] = new JsonArray(Maul("Mazo izquierdo de ejemplo"), Maul("Mazo derecho de ejemplo")),
        },
        ["seats"] = new JsonArray(
            new JsonObject
            {
                ["key"] = "mando", ["role"] = "pilot", ["sizes"] = new JsonArray("Small", "Medium"),
                ["enter"] = new JsonObject { ["cost"] = "halfMovement" }, ["exit"] = new JsonObject { ["cost"] = "halfMovement" }, ["cover"] = "total",
                ["whileInside"] = new JsonObject
                {
                    ["merge"] = new JsonObject { ["abilities"] = new JsonObject { ["str"] = "entity" } },
                    ["suspend"] = new JsonObject { ["armor"] = true, ["modifierKinds"] = new JsonArray("ArmorClassFormula") },
                },
            },
            new JsonObject { ["key"] = "banco", ["role"] = "passenger", ["fromLevel"] = 10, ["enter"] = new JsonObject { ["cost"] = "action" }, ["cover"] = "total" }),
        ["sharedDamage"] = new JsonArray(new JsonObject { ["role"] = "pilot", ["fraction"] = "1/2" }),
        ["control"] = new JsonObject
        {
            ["turn"] = "pilot", ["moveWithoutAction"] = true, ["reaction"] = "pilot", ["attacks"] = "pilot:attacksPerAction",
            ["convertedActions"] = new JsonArray("attack", "dash", "disengage", "hide", "useObject"),
            ["attackAbility"] = new JsonObject { ["from"] = "pilot", ["choose"] = new JsonArray("str", "dex", "int") },
        },
        ["withoutPilot"] = new JsonObject { ["orders"] = new JsonArray("wait", "follow"), ["followMaxDistance"] = 30 },
        ["onZero"] = "inactive",
        ["repairs"] = new JsonObject
        {
            ["quick"] = new JsonObject { ["time"] = "1 minute", ["speedFraction"] = "1/2" },
            ["shortRest"] = new JsonObject { ["hitDice"] = "owner", ["perDie"] = "die+owner:mod:int" },
            ["longRest"] = "full",
        },
        ["replacement"] = new JsonObject { ["cost"] = new JsonObject { ["amount"] = 400, ["currency"] = "gp" } },
        ["slots"] = new JsonArray(new JsonObject { ["key"] = "garra" }),
    };

    private static JsonObject Maul(string name) => new()
    {
        ["name"] = name,
        ["range"] = "5 ft",
        ["damage"] = new JsonArray(new JsonObject { ["dice"] = "2d6", ["type"] = "bludgeoning" }),
    };

    private static JsonObject FormRule() => new()
    {
        ["key"] = Form,
        ["kind"] = "form",
        ["name"] = "Forma de ejemplo",
        ["forms"] = new JsonObject { ["creatureIndexes"] = new JsonArray("wolf", "panther") },
    };

    private static JsonObject CatFormRule() => new()
    {
        ["key"] = CatForm,
        ["kind"] = "form",
        ["forms"] = new JsonObject { ["creatureIndexes"] = new JsonArray("cat") },
    };

    private static JsonObject EntityPack(JsonObject vehicle, JsonObject form) => new()
    {
        ["formatVersion"] = 1,
        ["id"] = PackId,
        ["name"] = "Vehículos de ejemplo",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(new JsonObject
        {
            ["extends"] = "fighter",
            ["subclasses"] = new JsonArray(new JsonObject
            {
                ["index"] = Subclass,
                ["name"] = "Mecánica de ejemplo",
                ["flavor"] = "Arquetipo marcial",
                ["description"] = new JsonArray("Texto de ejemplo."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(
                        Feature("vehiculos-ejemplo-taller", "Taller de ejemplo", vehicle, new JsonArray(new JsonObject
                        {
                            ["kind"] = "InitiativeBonus", ["value"] = 2, ["condition"] = new JsonObject { ["seatRole"] = "Pilot" },
                        })),
                        Feature("vehiculos-ejemplo-muda", "Muda de ejemplo", form, null),
                        Feature("vehiculos-ejemplo-gato", "Gato de ejemplo", CatFormRule(), null)),
                }, new JsonObject
                {
                    ["level"] = 5,
                    ["features"] = new JsonArray(new JsonObject
                    {
                        ["index"] = "vehiculos-ejemplo-doble", ["name"] = "Doble golpe de ejemplo", ["description"] = new JsonArray("Texto de ejemplo."),
                        ["modifiers"] = new JsonArray(new JsonObject { ["kind"] = "AttacksPerAction", ["value"] = 2 }),
                    }),
                }),
            }),
        }),
    };

    private static JsonObject Feature(string index, string name, JsonObject entity, JsonArray? modifiers)
    {
        var feature = new JsonObject { ["index"] = index, ["name"] = name, ["description"] = new JsonArray("Texto de ejemplo."), ["entity"] = entity };
        if (modifiers is not null)
        {
            feature["modifiers"] = modifiers;
        }

        return feature;
    }
}
