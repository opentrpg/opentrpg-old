namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;

public static class Dnd5ePreReleaseCatchUp
{
    public static IReadOnlyList<string> Steps { get; } =
    [
        "ALTER TABLE \"CatalogBackgrounds\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClassLevels\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"CountsAsCasterLevel\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"Description\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"IsAuxiliary\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"SkillChoicesJson\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogClasses\" ALTER COLUMN \"SubclassLevel\" DROP DEFAULT",
        "ALTER TABLE \"CatalogConditions\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogFeatures\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogOptions\" ALTER COLUMN \"CreationOnly\" DROP DEFAULT",
        "ALTER TABLE \"CatalogOptions\" ALTER COLUMN \"Repeatable\" DROP DEFAULT",
        "ALTER TABLE \"CatalogOptions\" ALTER COLUMN \"Starter\" DROP DEFAULT",
        "ALTER TABLE \"CatalogRaces\" ALTER COLUMN \"Resistances\" DROP DEFAULT",
        "ALTER TABLE \"CatalogRaces\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSpells\" ALTER COLUMN \"Category\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSpells\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSubclassLevels\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSubclasses\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSubraces\" ALTER COLUMN \"Resistances\" DROP DEFAULT",
        "ALTER TABLE \"CatalogSubraces\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CatalogTraits\" ALTER COLUMN \"Source\" DROP DEFAULT",
        "ALTER TABLE \"CharacterResources\" ALTER COLUMN \"RollsPending\" DROP DEFAULT",
        "ALTER TABLE \"Dnd5eCharacters\" ALTER COLUMN \"DesperationPoints\" DROP DEFAULT",
        "ALTER TABLE \"Dnd5eCharacters\" ALTER COLUMN \"InspirationPoints\" DROP DEFAULT",
    ];
}
