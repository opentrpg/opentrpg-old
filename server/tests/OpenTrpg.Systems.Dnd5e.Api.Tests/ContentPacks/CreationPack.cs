using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static partial class CreationPack
{
    public const string Id = "vacio-prueba";

    public static string I(string name) => $"{Id}-{name}";

    public static JsonObject Build() => new()
    {
        ["formatVersion"] = 1,
        ["system"] = "dnd5e",
        ["id"] = Id,
        ["name"] = "Crónicas del vacío (prueba)",
        ["version"] = "1.0.0",
        ["classes"] = new JsonArray(Herald(), Keeper(), Penitent(), Scribe(), Smith(), Lookout(), Veil(), Tamer()),
        ["optionSets"] = new JsonArray(Signals(), Tactics(), Heritages()),
        ["feats"] = Feats(),
        ["optionalRules"] = StarterRules(),
        ["races"] = Races(),
        ["items"] = Items(),
    };

    public static JsonObject Renamed(JsonObject pack, string id)
    {
        var json = pack.ToJsonString().Replace($"\"{Id}\"", $"\"{id}\"", StringComparison.Ordinal)
            .Replace($"{Id}-", $"{id}-", StringComparison.Ordinal);
        return JsonNode.Parse(json)!.AsObject();
    }

    public static JsonArray Levels(Func<int, JsonObject?>? level = null)
    {
        var levels = new JsonArray();
        for (var number = 1; number <= 20; number++)
        {
            levels.Add(level?.Invoke(number) ?? new JsonObject { ["level"] = number });
        }

        return levels;
    }

    public static JsonObject Class(string index, string name, int hitDie, JsonObject? extra = null)
    {
        var result = new JsonObject
        {
            ["index"] = I(index),
            ["name"] = name,
            ["hitDie"] = hitDie,
            ["savingThrows"] = new JsonArray("str", "cha"),
            ["proficiencies"] = new JsonObject { ["armor"] = new JsonArray("Light Armor"), ["weapons"] = new JsonArray("Simple Weapons") },
            ["skillChoices"] = new JsonObject { ["choose"] = 2, ["from"] = new JsonArray("athletics", "history", "insight", "persuasion") },
            ["description"] = new JsonArray("Clase ficticia de prueba."),
            ["multiclassing"] = new JsonObject(),
            ["levels"] = Levels(),
        };
        foreach (var (key, value) in extra ?? [])
        {
            result[key] = value?.DeepClone();
        }

        return result;
    }

    private static JsonObject Herald() => Class("heraldo", "Heraldo de bruma", 10, new JsonObject
    {
        ["multiclassing"] = new JsonObject
        {
            ["prerequisites"] = new JsonObject
            {
                ["anyOf"] = new JsonArray(new JsonObject { ["str"] = 13 }, new JsonObject { ["dex"] = 13 }),
                ["cha"] = 13,
            },
            ["proficiencies"] = new JsonObject { ["armor"] = new JsonArray("light", "medium") },
            ["proficienciesByLevel"] = new JsonObject
            {
                ["2"] = new JsonObject { ["armor"] = new JsonArray("heavy") },
                ["3"] = new JsonObject { ["armor"] = new JsonArray("exotic") },
            },
        },
        ["levelChoices"] = new JsonArray(new JsonObject
        {
            ["level"] = 2,
            ["key"] = "tacticas",
            ["name"] = "Tácticas",
            ["kind"] = "OptionSet",
            ["setId"] = I("tacticas"),
            ["choose"] = 1,
            ["from"] = new JsonArray(I("tactica-niebla"), "fighting-style-defense", I("senal-basica")),
        }),
    });

    private static JsonObject Penitent() => Class("penitente", "Penitente de ceniza", 8, new JsonObject
    {
        ["savingThrows"] = new JsonArray("wis", "con"),
        ["multiclassing"] = new JsonObject { ["prerequisites"] = new JsonObject { ["wis"] = 13 } },
        ["spellcasting"] = new JsonObject
        {
            ["ability"] = "wis",
            ["progression"] = "hitPoints",
            ["preparation"] = "prepared",
            ["preparedFormula"] = "mod:wis+halfClassLevel",
            ["maxSpellLevel"] = new JsonObject { ["1"] = 1, ["5"] = 2, ["9"] = 3, ["13"] = 4, ["17"] = 5 },
            ["usesResource"] = I("plegarias"),
            ["hitPointCost"] = new JsonArray(5, 10, 20, 30, 45),
            ["cantripsKnown"] = new JsonObject { ["1"] = 2, ["10"] = 3 },
        },
        ["spellList"] = new JsonArray(new JsonObject { ["class"] = "cleric" }),
        ["resources"] = new JsonArray(new JsonObject
        {
            ["key"] = I("plegarias"),
            ["name"] = "Plegarias",
            ["max"] = new JsonObject { ["byLevel"] = new JsonObject { ["1"] = 2, ["5"] = 5, ["10"] = 8, ["20"] = 15 } },
            ["recharge"] = "LongRest",
        }),
    });

    private static JsonObject Scribe() => Class("escriba", "Escriba de rituales", 8, new JsonObject
    {
        ["savingThrows"] = new JsonArray("int", "wis"),
        ["spellcasting"] = new JsonObject
        {
            ["ability"] = "int",
            ["progression"] = "ritualsOnly",
            ["ritual"] = true,
            ["maxSpellLevel"] = new JsonObject { ["1"] = 1, ["5"] = 2, ["9"] = 3 },
            ["treatAsRitual"] = new JsonArray("mage-armor"),
        },
        ["levelChoices"] = new JsonArray(
            new JsonObject
            {
                ["level"] = 1,
                ["key"] = "rituales",
                ["name"] = "Rituales",
                ["kind"] = "SpellbookSpells",
                ["choose"] = 4,
                ["filter"] = new JsonObject { ["spellList"] = "any", ["ritualOnly"] = true, ["spellLevels"] = new JsonArray(1) },
            },
            new JsonObject
            {
                ["level"] = 2,
                ["key"] = "rituales-2",
                ["name"] = "Rituales",
                ["kind"] = "SpellbookSpells",
                ["choose"] = 1,
                ["filter"] = new JsonObject { ["spellList"] = "wizard", ["ritualOnly"] = true, ["maxSpellLevelBySlots"] = true },
            }),
    });

    private static JsonObject Smith() => Class("forjador", "Forjador", 10, new JsonObject
    {
        ["subclassFlavor"] = "Taller",
        ["subclassLevel"] = 3,
        ["subclasses"] = new JsonArray(
            new JsonObject
            {
                ["index"] = I("taller-pacto"),
                ["name"] = "Taller del pacto",
                ["description"] = new JsonArray("Subclase ficticia."),
                ["spellcasting"] = new JsonObject { ["progression"] = "pact", ["ability"] = "int", ["fromLevel"] = 3, ["spellList"] = "warlock", ["spellsKnown"] = new JsonObject { ["3"] = 2 } },
            },
            new JsonObject
            {
                ["index"] = I("taller-tabla"),
                ["name"] = "Taller de la tabla",
                ["description"] = new JsonArray("Subclase ficticia."),
                ["spellcasting"] = new JsonObject
                {
                    ["progression"] = "table",
                    ["ability"] = "int",
                    ["fromLevel"] = 3,
                    ["spellList"] = "wizard",
                    ["spellsKnown"] = new JsonObject { ["3"] = 2 },
                    ["slots"] = new JsonObject { ["3"] = new JsonArray(2), ["7"] = new JsonArray(0, 3) },
                },
            }),
    });

    private static JsonObject Lookout() => Class("vigia", "Vigía arcano", 8, new JsonObject
    {
        ["spellcastingAbility"] = "int",
        ["multiclassSpellcasting"] = "none",
        ["spellPreparation"] = "known",
        ["spellList"] = new JsonArray(new JsonObject { ["class"] = "wizard" }),
        ["levels"] = Levels(n => new JsonObject { ["level"] = n, ["cantripsKnown"] = n < 10 ? 2 : 3 }),
        ["subclassFlavor"] = "Torre",
        ["subclassLevel"] = 3,
        ["subclasses"] = new JsonArray(new JsonObject
        {
            ["index"] = I("torre-tercio"),
            ["name"] = "Torre del tercio",
            ["description"] = new JsonArray("Subclase ficticia."),
            ["spellcasting"] = new JsonObject { ["progression"] = "third", ["ability"] = "int", ["fromLevel"] = 3, ["spellList"] = "wizard", ["spellsKnown"] = new JsonObject { ["3"] = 3, ["4"] = 4 } },
        }),
    });
}
