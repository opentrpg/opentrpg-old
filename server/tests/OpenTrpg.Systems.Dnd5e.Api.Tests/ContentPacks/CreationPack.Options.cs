using System.Text.Json.Nodes;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

internal static partial class CreationPack
{
    private static JsonObject Veil() => Class("velo", "Iniciado del velo", 6, new JsonObject
    {
        ["auxiliary"] = true,
        ["prerequisites"] = new JsonObject { ["classFeature"] = "spellcasting" },
        ["countsAsCasterLevel"] = true,
        ["multiclassing"] = new JsonObject { ["proficiencies"] = new JsonObject { ["tools"] = new JsonArray("Kit de ejemplo") } },
        ["levels"] = new JsonArray(new JsonObject
        {
            ["level"] = 1,
            ["features"] = new JsonArray(new JsonObject { ["index"] = I("velo-tenue"), ["name"] = "Velo tenue", ["description"] = new JsonArray("Texto de ejemplo.") }),
        }),
    });

    private static JsonObject Tamer() => Class("domador", "Domador de ecos", 10, new JsonObject
    {
        ["auxiliary"] = true,
        ["prerequisites"] = new JsonObject { ["characterLevel"] = 3 },
        ["prerequisitesText"] = "Nivel 3 y haber escuchado un eco (texto ficticio).",
        ["localized"] = new JsonObject { ["es"] = new JsonObject { ["prerequisitesText"] = "Nivel 3 y un eco escuchado (traducción ficticia)." } },
        ["levels"] = new JsonArray(new JsonObject { ["level"] = 1 }),
    });

    private static JsonObject Tactics() => new()
    {
        ["setId"] = I("tacticas"),
        ["name"] = "Tácticas",
        ["options"] = new JsonArray(Option("tactica-niebla", "Táctica de niebla", null), Option("tactica-oculta", "Táctica oculta", null)),
    };

    private static JsonObject Keeper() => Class("guardian", "Guardián de faros", 10, new JsonObject
    {
        ["subclassFlavor"] = "Orden",
        ["subclassLevel"] = 3,
        ["levelChoices"] = new JsonArray(
            new JsonObject { ["level"] = 2, ["key"] = "senales", ["name"] = "Señales", ["kind"] = "OptionSet", ["setId"] = I("senales"), ["choose"] = 1 },
            new JsonObject { ["level"] = 5, ["key"] = "senales-5", ["name"] = "Señales", ["kind"] = "OptionSet", ["setId"] = I("senales"), ["choose"] = 1 },
            new JsonObject { ["level"] = 9, ["key"] = "senales-9", ["name"] = "Señales", ["kind"] = "OptionSet", ["setId"] = I("senales"), ["choose"] = 1 },
            new JsonObject { ["level"] = 4, ["key"] = "asi", ["name"] = "Mejora o señal", ["kind"] = "AsiOrFeat", ["choose"] = 1, ["alsoFrom"] = new JsonArray(I("senales")) }),
        ["subclasses"] = new JsonArray(
            new JsonObject
            {
                ["index"] = I("orden-llama"),
                ["name"] = "Orden de la Llama",
                ["description"] = new JsonArray("Subclase ficticia."),
                ["levels"] = new JsonArray(new JsonObject
                {
                    ["level"] = 3,
                    ["features"] = new JsonArray(new JsonObject { ["index"] = I("llama-guia"), ["name"] = "Llama guía", ["description"] = new JsonArray("Texto de ejemplo.") }),
                    ["grants"] = new JsonObject { ["options"] = new JsonArray(I("farolillo")) },
                }),
            },
            new JsonObject
            {
                ["index"] = I("orden-yunque"),
                ["name"] = "Orden del Yunque",
                ["description"] = new JsonArray("Subclase ficticia."),
                ["prerequisites"] = new JsonObject { ["abilities"] = new JsonObject { ["str"] = 15 } },
            }),
    });

    private static JsonObject Signals() => new()
    {
        ["setId"] = I("senales"),
        ["name"] = "Señales",
        ["options"] = new JsonArray(
            Option("senal-basica", "Señal básica", null),
            Option("senal-doble", "Señal doble", new JsonObject { ["options"] = new JsonArray(I("senal-basica")) }, new JsonObject { ["options"] = new JsonArray(I("destello")) }),
            Option("faro-del-yunque", "Faro del yunque", new JsonObject { ["subclasses"] = new JsonArray(I("orden-yunque")) }),
            Option("luz-arcana", "Luz arcana", new JsonObject { ["classFeature"] = "spellcasting" }),
            Option("destello", "Destello", new JsonObject
            {
                ["anyOf"] = new JsonArray(
                    new JsonObject { ["abilities"] = new JsonObject { ["int"] = 14 } },
                    new JsonObject { ["abilities"] = new JsonObject { ["wis"] = 14 } }),
            }),
            Option("veterano", "Veterano del faro", new JsonObject { ["characterLevel"] = 5 }),
            Option("foco-firme", "Foco firme", new JsonObject { ["spellcastingAbilityMin"] = 15 }),
            Option("farolillo", "Farolillo", new JsonObject { ["sizes"] = new JsonArray("small") }),
            Option("del-heraldo", "Eco del heraldo", new JsonObject { ["classes"] = new JsonArray(I("heraldo")) }),
            Choir()),
    };

    private static JsonObject Choir()
    {
        var option = Option("senal-coro", "Señal de coro", null);
        option["choices"] = new JsonArray(
            new JsonObject { ["key"] = "tactica", ["name"] = "Táctica del coro", ["kind"] = "OptionSet", ["setId"] = I("tacticas"), ["choose"] = 1 },
            new JsonObject { ["key"] = "habilidad", ["name"] = "Habilidad del coro", ["kind"] = "Skill", ["choose"] = 1, ["from"] = new JsonArray("arcana", "stealth") });
        option["levelChoices"] = new JsonArray(
            new JsonObject { ["level"] = 5, ["key"] = "coro-5", ["name"] = "Voz del coro", ["kind"] = "Skill", ["choose"] = 1, ["from"] = new JsonArray("religion", "nature") });
        return option;
    }

    private static JsonArray Feats() =>
    [
        new JsonObject
        {
            ["index"] = I("vigia-del-eco"),
            ["name"] = "Vigía del eco",
            ["description"] = new JsonArray("Dote ficticia."),
            ["choices"] = new JsonArray(
                new JsonObject { ["key"] = "salvacion", ["name"] = "Salvación", ["kind"] = "SavingThrow", ["choose"] = 1 },
                new JsonObject
                {
                    ["key"] = "arma",
                    ["name"] = "Arma exótica",
                    ["kind"] = "Weapon",
                    ["choose"] = 1,
                    ["filter"] = new JsonObject { ["weaponCategories"] = new JsonArray("exotic"), ["firearms"] = false },
                }),
        },
        new JsonObject { ["index"] = I("lazo-de-sangre"), ["name"] = "Lazo de sangre", ["creationOnly"] = true, ["description"] = new JsonArray("Dote ficticia.") },
        new JsonObject
        {
            ["index"] = I("chispa-temprana"),
            ["name"] = "Chispa temprana",
            ["starter"] = true,
            ["description"] = new JsonArray("Dote ficticia."),
            ["grants"] = new JsonObject { ["skills"] = new JsonArray("perception") },
        },
    ];

    private static JsonObject Heritages() => new()
    {
        ["setId"] = I("herencias"),
        ["name"] = "Herencias",
        ["options"] = new JsonArray(
            Option("herencia-niebla", "Herencia de niebla", null, new JsonObject { ["skills"] = new JsonArray("stealth") }),
            Option("herencia-ceniza", "Herencia de ceniza", null)),
    };

    private static JsonArray Races() =>
    [
        new JsonObject
        {
            ["index"] = I("medio-vacio"),
            ["name"] = "Medio vacío",
            ["speed"] = 30,
            ["size"] = "Medium",
            ["languages"] = new JsonArray("Common"),
            ["choices"] = new JsonObject
            {
                ["abilityBonuses"] = new JsonObject { ["choose"] = 2, ["amount"] = 1 },
                ["feats"] = new JsonObject { ["choose"] = 1, ["setId"] = I("herencias") },
            },
        },
        new JsonObject
        {
            ["index"] = I("eco"),
            ["name"] = "Eco",
            ["speed"] = 30,
            ["size"] = "Medium",
            ["languages"] = new JsonArray("Common"),
            ["grants"] = new JsonObject
            {
                ["spells"] = new JsonArray(new JsonObject { ["index"] = "cure-wounds", ["minLevel"] = 3 }),
                ["spellcastingAbility"] = "wis",
            },
            ["subraces"] = new JsonArray(new JsonObject
            {
                ["index"] = I("eco-temprano"),
                ["name"] = "Eco temprano",
                ["grants"] = new JsonObject
                {
                    ["spells"] = new JsonArray(new JsonObject { ["index"] = "cure-wounds", ["minLevel"] = 1 }),
                    ["spellcastingAbility"] = "wis",
                },
            }),
        },
    ];

    private static JsonObject Option(string index, string name, JsonObject? prerequisites, JsonObject? grants = null)
    {
        var option = new JsonObject { ["index"] = I(index), ["name"] = name, ["description"] = new JsonArray("Opción ficticia.") };
        if (prerequisites is not null)
        {
            option["prerequisites"] = prerequisites;
        }

        if (grants is not null)
        {
            option["grants"] = grants;
        }

        return option;
    }
}
