namespace OpenTrpg.Systems.Dnd5e.Api.Tests;

internal static partial class SrdSnapshot
{
    private const string AsiRogue = "The rogue gets an ability score improvement at levels 4, 8, 10, 12, 16 and 19: the old "
        + "dataset counted them wrong from level 11 on; the pack takes them from the AsiOrFeat rules of level-choices.json.";

    private const string SupremeHealing = "Supreme Healing is a feature of the Life Domain (life-17 lists it); the old dataset "
        + "left it without subclass.";

    private const string ResourceMax = "The pack importer writes the maximum of a resource as the formula text (\"1\" "
        + "instead of 1); LevelChoiceJson.ParseResource reads both the same.";

    private const string Trimmed = "The pack importer trims the paragraphs and drops the empty ones (trailing spaces "
        + "and an empty paragraph of the old dataset).";

    private const string ToolDescriptions = "The tool vocabulary (reference.tools) carries the description of the equipment entry "
        + "of each tool; the old dataset left the vocabulary without text.";

    private const string PrerequisitePrefix = "The pack importer drops the \"Prerequisite:\" prefix of prerequisitesText, so the "
        + "stored text carries no language-specific label.";

    private const string Multiclassing = "The SRD pack carries each class's multiclass prerequisites and proficiencies "
        + "(MulticlassJson); the old dataset left them to a table in code.";

    private const string ClassResource = "The SRD feature carries the class resource it grants (ResourceJson); the old dataset left the "
        + "resources to a table in code.";

    private const string PlayerRestore = "The SRD feature carries the class resource it grants (ResourceJson) and lets the player "
        + "restore it (playerRestore); the old dataset left both to code.";

    private const string ClassModifier = "The SRD feature carries its sheet rule as modifiers (unarmored defense as ArmorClassFormula, "
        + "martial arts as MartialArts, aura of protection as SaveBonus); the old dataset left them to code.";

    private const string Spellcasting = "The SRD class declares how it casts (SpellPreparation, SpellbookStartingSpells) and the rogue "
        + "expertise lists thieves' tools in its filter; the old dataset left both to code.";

    private const string ExtraAttack = "The SRD Extra Attack features carry an AttacksPerAction "
        + "modifier; the old dataset always made one attack per Attack action.";

    private const string SubclassSpells = "The SRD domain and oath spells are granted always prepared by the subclass's first level "
        + "(grants.spells with minLevel); the old dataset left them out.";

    private const string Panel = "The SRD class carries its combat panel (PanelJson); the old dataset left it to app code.";

    private const string ClassColor = "The SRD class declares its colour (Color); the old dataset had none and the app kept a map.";

    private const string Headings = "The converter writes the heading lines of the dataset as bold paragraphs: packs reject "
        + "headings (docs/content-packs.md, Text format).";

    private const string ArmorStrength = "The SRD dwarf ignores the Strength requirement of heavy armor for its speed "
        + "(grants.ignoreArmorStrength); the old dataset left it out.";

    private const string SubclassProficiencies = "The SRD Life Domain grants heavy armor proficiency from its first level "
        + "(grants.armor); the old dataset left it out.";
}
