using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class InitialDnd5eSchema : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "CatalogAbilityScoreMethods",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Kind = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    DataJson = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogAbilityScoreMethods", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogBackgrounds",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    FeatureName = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    FeatureDescription = table.Column<string>(type: "text", nullable: false),
                    StartingEquipmentText = table.Column<string>(type: "text", nullable: false),
                    StartingEquipmentJson = table.Column<string>(type: "text", nullable: true),
                    ChoicesJson = table.Column<string>(type: "text", nullable: true),
                    PersonalityJson = table.Column<string>(type: "text", nullable: true),
                    OptionalTablesJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogBackgrounds", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogClasses",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    HitDie = table.Column<int>(type: "integer", nullable: false),
                    SavingThrows = table.Column<string>(type: "text", nullable: false),
                    ProficiencyNames = table.Column<string>(type: "text", nullable: false),
                    SpellcastingAbility = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: true),
                    IsSpellcaster = table.Column<bool>(type: "boolean", nullable: false),
                    SpellcastingLevel = table.Column<int>(type: "integer", nullable: false),
                    IsPactCaster = table.Column<bool>(type: "boolean", nullable: false),
                    SpellPreparation = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: true),
                    SpellbookStartingSpells = table.Column<int>(type: "integer", nullable: true),
                    SubclassFlavor = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    SkillChoicesJson = table.Column<string>(type: "text", nullable: false),
                    StartingEquipmentText = table.Column<string>(type: "text", nullable: false),
                    StartingEquipmentJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true),
                    Description = table.Column<string>(type: "text", nullable: false),
                    SubclassLevel = table.Column<int>(type: "integer", nullable: false),
                    SpellcastingJson = table.Column<string>(type: "text", nullable: true),
                    MulticlassJson = table.Column<string>(type: "text", nullable: true),
                    ResourcesJson = table.Column<string>(type: "text", nullable: true),
                    SpellListJson = table.Column<string>(type: "text", nullable: true),
                    IsAuxiliary = table.Column<bool>(type: "boolean", nullable: false),
                    PrerequisitesJson = table.Column<string>(type: "text", nullable: true),
                    PrerequisitesText = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: true),
                    CountsAsCasterLevel = table.Column<bool>(type: "boolean", nullable: false),
                    SaveDcsJson = table.Column<string>(type: "text", nullable: true),
                    PanelJson = table.Column<string>(type: "text", nullable: true),
                    Color = table.Column<string>(type: "character varying(7)", maxLength: 7, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogClasses", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogConditions",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogConditions", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogEquipmentCategories",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    ItemIndexes = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogEquipmentCategories", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogHitPointModes",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Kind = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogHitPointModes", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogItemDescriptionOverrides",
                columns: table => new
                {
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ItemIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Description = table.Column<string>(type: "text", nullable: false),
                    OriginalDescription = table.Column<string>(type: "text", nullable: false),
                    ImportedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogItemDescriptionOverrides", x => new { x.Source, x.ItemIndex });
                });

            migrationBuilder.CreateTable(
                name: "CatalogLevelChoiceRules",
                columns: table => new
                {
                    Id = table.Column<string>(type: "character varying(308)", maxLength: 308, nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SubclassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    Key = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Kind = table.Column<string>(type: "character varying(32)", maxLength: 32, nullable: false),
                    SetId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Choose = table.Column<int>(type: "integer", nullable: false),
                    FromJson = table.Column<string>(type: "text", nullable: true),
                    FilterJson = table.Column<string>(type: "text", nullable: true),
                    ReplacePolicy = table.Column<string>(type: "text", nullable: true),
                    ReplaceLevelsJson = table.Column<string>(type: "text", nullable: true),
                    ReplaceRest = table.Column<string>(type: "text", nullable: true),
                    ReplaceCount = table.Column<int>(type: "integer", nullable: true),
                    Cumulative = table.Column<bool>(type: "boolean", nullable: false),
                    Note = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: false),
                    After = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    AlsoFromJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogLevelChoiceRules", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "CatalogNpcNameTables",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Races = table.Column<string>(type: "text", nullable: false),
                    Starts = table.Column<string>(type: "text", nullable: false),
                    Middles = table.Column<string>(type: "text", nullable: false),
                    Ends = table.Column<string>(type: "text", nullable: false),
                    Families = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogNpcNameTables", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogOptionalRules",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Kind = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    ParametersJson = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogOptionalRules", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogOptions",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SetId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    Trigger = table.Column<string>(type: "character varying(160)", maxLength: 160, nullable: true),
                    Sound = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    PrerequisitesText = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: true),
                    PrerequisitesJson = table.Column<string>(type: "text", nullable: true),
                    ModifiersJson = table.Column<string>(type: "text", nullable: false),
                    AbilityIncreaseJson = table.Column<string>(type: "text", nullable: true),
                    GrantsJson = table.Column<string>(type: "text", nullable: true),
                    ResourceJson = table.Column<string>(type: "text", nullable: true),
                    CostJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true),
                    Category = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: true),
                    Parent = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    CreationOnly = table.Column<bool>(type: "boolean", nullable: false),
                    Starter = table.Column<bool>(type: "boolean", nullable: false),
                    Repeatable = table.Column<bool>(type: "boolean", nullable: false),
                    ItemEffectsJson = table.Column<string>(type: "text", nullable: true),
                    EntityJson = table.Column<string>(type: "text", nullable: true),
                    EntityUpgradeJson = table.Column<string>(type: "text", nullable: true),
                    TriggersJson = table.Column<string>(type: "text", nullable: true),
                    CountersJson = table.Column<string>(type: "text", nullable: true),
                    ChoicesJson = table.Column<string>(type: "text", nullable: true),
                    LevelChoicesJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogOptions", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogOptionSets",
                columns: table => new
                {
                    SetId = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogOptionSets", x => x.SetId);
                });

            migrationBuilder.CreateTable(
                name: "CatalogRaces",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Speed = table.Column<int>(type: "integer", nullable: false),
                    Size = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    AbilityBonusesJson = table.Column<string>(type: "text", nullable: false),
                    TraitIndexes = table.Column<string>(type: "text", nullable: false),
                    Languages = table.Column<string>(type: "text", nullable: false),
                    Age = table.Column<string>(type: "text", nullable: false),
                    Alignment = table.Column<string>(type: "text", nullable: false),
                    SizeDescription = table.Column<string>(type: "text", nullable: false),
                    SubraceIndexes = table.Column<string>(type: "text", nullable: false),
                    ChoicesJson = table.Column<string>(type: "text", nullable: true),
                    Resistances = table.Column<string>(type: "text", nullable: false),
                    GrantsJson = table.Column<string>(type: "text", nullable: true),
                    HeightWeightJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogRaces", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogRollTables",
                columns: table => new
                {
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    Key = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Dice = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    SubclassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    EntriesJson = table.Column<string>(type: "text", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogRollTables", x => new { x.Source, x.Key });
                });

            migrationBuilder.CreateTable(
                name: "CatalogSkills",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    AbilityIndex = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: false),
                    Description = table.Column<string>(type: "text", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSkills", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogSounds",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Format = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    DurationMs = table.Column<int>(type: "integer", nullable: false),
                    Data = table.Column<byte[]>(type: "bytea", nullable: false),
                    Sha256 = table.Column<string>(type: "character varying(64)", maxLength: 64, nullable: false),
                    Attribution = table.Column<string>(type: "text", nullable: true),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSounds", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogEventSounds",
                columns: table => new
                {
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    Event = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: false),
                    SoundIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogEventSounds", x => new { x.Source, x.Event });
                });

            migrationBuilder.CreateTable(
                name: "CatalogSpells",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    SearchText = table.Column<string>(type: "text", nullable: false, defaultValue: ""),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    School = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    CastingTime = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Range = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Components = table.Column<string>(type: "text", nullable: false),
                    Material = table.Column<string>(type: "text", nullable: true),
                    Duration = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Concentration = table.Column<bool>(type: "boolean", nullable: false),
                    Ritual = table.Column<bool>(type: "boolean", nullable: false),
                    Trigger = table.Column<string>(type: "character varying(160)", maxLength: 160, nullable: true),
                    Sound = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Description = table.Column<string>(type: "text", nullable: false),
                    HigherLevel = table.Column<string>(type: "text", nullable: false),
                    ClassIndexes = table.Column<string>(type: "text", nullable: false),
                    SubclassIndexes = table.Column<string>(type: "text", nullable: false),
                    AttackType = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: true),
                    DamageJson = table.Column<string>(type: "text", nullable: true),
                    HealJson = table.Column<string>(type: "text", nullable: true),
                    DcAbility = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: true),
                    Category = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSpells", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogSpellTags",
                columns: table => new
                {
                    Tag = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SpellIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSpellTags", x => new { x.Source, x.Tag, x.SpellIndex });
                });

            migrationBuilder.CreateTable(
                name: "CatalogTraits",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    RaceIndexes = table.Column<string>(type: "text", nullable: false),
                    SubraceIndexes = table.Column<string>(type: "text", nullable: false),
                    ResourceJson = table.Column<string>(type: "text", nullable: true),
                    TriggersJson = table.Column<string>(type: "text", nullable: true),
                    CountersJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogTraits", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogTrinkets",
                columns: table => new
                {
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    Roll = table.Column<int>(type: "integer", nullable: false),
                    ItemIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogTrinkets", x => new { x.Source, x.Roll });
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eCampaignRules",
                columns: table => new
                {
                    CampaignId = table.Column<Guid>(type: "uuid", nullable: false),
                    OptionalRulesJson = table.Column<string>(type: "text", nullable: false),
                    HitPointModesJson = table.Column<string>(type: "text", nullable: true),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eCampaignRules", x => x.CampaignId);
                    table.ForeignKey(
                        name: "FK_Dnd5eCampaignRules_Campaigns_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "Campaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eCharacters",
                columns: table => new
                {
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    PersonalityTraits = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    Ideals = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    Bonds = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    Flaws = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: false),
                    HeightInches = table.Column<int>(type: "integer", nullable: true),
                    WeightPounds = table.Column<int>(type: "integer", nullable: true),
                    ContentSnapshotsJson = table.Column<string>(type: "text", nullable: false),
                    CountersJson = table.Column<string>(type: "text", nullable: false, defaultValue: "[]"),
                    RaceIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    SubraceIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    BackgroundIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Alignment = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    ApplyRacialBonuses = table.Column<bool>(type: "boolean", nullable: false),
                    HpMode = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    BaseStr = table.Column<int>(type: "integer", nullable: false),
                    BaseDex = table.Column<int>(type: "integer", nullable: false),
                    BaseCon = table.Column<int>(type: "integer", nullable: false),
                    BaseInt = table.Column<int>(type: "integer", nullable: false),
                    BaseWis = table.Column<int>(type: "integer", nullable: false),
                    BaseCha = table.Column<int>(type: "integer", nullable: false),
                    HitPointsCurrent = table.Column<int>(type: "integer", nullable: false),
                    TemporaryHitPoints = table.Column<int>(type: "integer", nullable: false),
                    DeathSaveSuccesses = table.Column<int>(type: "integer", nullable: false),
                    DeathSaveFailures = table.Column<int>(type: "integer", nullable: false),
                    IsDead = table.Column<bool>(type: "boolean", nullable: false),
                    ExhaustionLevel = table.Column<int>(type: "integer", nullable: false),
                    ConditionsJson = table.Column<string>(type: "text", nullable: false),
                    StatesJson = table.Column<string>(type: "text", nullable: false),
                    ConcentratingOnSpellIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Inspiration = table.Column<bool>(type: "boolean", nullable: false),
                    InspirationPoints = table.Column<int>(type: "integer", nullable: false),
                    HitDiceUsedJson = table.Column<string>(type: "text", nullable: false),
                    ItemEnhancementsJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    BackgroundDetail = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    PendingLevelUpTo = table.Column<int>(type: "integer", nullable: true),
                    LevelGrantedByUserId = table.Column<Guid>(type: "uuid", nullable: true),
                    LevelGrantedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    SpellPreparationPending = table.Column<bool>(type: "boolean", nullable: false),
                    SpellPreparationReason = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eCharacters", x => x.CharacterId);
                    table.ForeignKey(
                        name: "FK_Dnd5eCharacters_Characters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Characters",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Dnd5eCharacters_Users_LevelGrantedByUserId",
                        column: x => x.LevelGrantedByUserId,
                        principalTable: "Users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eCreatures",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    SearchText = table.Column<string>(type: "text", nullable: false, defaultValue: ""),
                    Type = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: false),
                    Subtype = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    Size = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    ChallengeRating = table.Column<double>(type: "double precision", nullable: false),
                    DataJson = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true),
                    CompanionOnly = table.Column<bool>(type: "boolean", nullable: false),
                    SameAs = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eCreatures", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eEncounters",
                columns: table => new
                {
                    CampaignId = table.Column<Guid>(type: "uuid", nullable: false),
                    Round = table.Column<int>(type: "integer", nullable: false),
                    ActiveCombatantId = table.Column<Guid>(type: "uuid", nullable: true),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eEncounters", x => x.CampaignId);
                    table.ForeignKey(
                        name: "FK_Dnd5eEncounters_Campaigns_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "Campaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eReferenceEntries",
                columns: table => new
                {
                    Kind = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: false),
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    DescriptionJson = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eReferenceEntries", x => new { x.Kind, x.Index });
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eRules",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Title = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    SearchText = table.Column<string>(type: "text", nullable: false, defaultValue: ""),
                    Category = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: false),
                    Body = table.Column<string>(type: "text", nullable: false),
                    Tags = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eRules", x => x.Index);
                });

            migrationBuilder.CreateTable(
                name: "CatalogClassLevels",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    ProfBonus = table.Column<int>(type: "integer", nullable: false),
                    AbilityScoreBonuses = table.Column<int>(type: "integer", nullable: false),
                    FeatureIndexes = table.Column<string>(type: "text", nullable: false),
                    ClassSpecificJson = table.Column<string>(type: "text", nullable: false),
                    CantripsKnown = table.Column<int>(type: "integer", nullable: true),
                    SpellsKnown = table.Column<int>(type: "integer", nullable: true),
                    SpellSlots = table.Column<string>(type: "text", nullable: false),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogClassLevels", x => x.Index);
                    table.ForeignKey(
                        name: "FK_CatalogClassLevels_CatalogClasses_ClassIndex",
                        column: x => x.ClassIndex,
                        principalTable: "CatalogClasses",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CatalogSubclasses",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Flavor = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    Description = table.Column<string>(type: "text", nullable: false),
                    SpellcastingJson = table.Column<string>(type: "text", nullable: true),
                    ExpandedSpellListJson = table.Column<string>(type: "text", nullable: true),
                    PrerequisitesJson = table.Column<string>(type: "text", nullable: true),
                    PrerequisitesText = table.Column<string>(type: "character varying(2000)", maxLength: 2000, nullable: true),
                    PanelJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSubclasses", x => x.Index);
                    table.ForeignKey(
                        name: "FK_CatalogSubclasses_CatalogClasses_ClassIndex",
                        column: x => x.ClassIndex,
                        principalTable: "CatalogClasses",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CatalogRaceExtensions",
                columns: table => new
                {
                    Id = table.Column<string>(type: "character varying(161)", maxLength: 161, nullable: false),
                    RaceIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    TraitIndexes = table.Column<string>(type: "text", nullable: false),
                    GrantsJson = table.Column<string>(type: "text", nullable: true),
                    HeightWeightJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogRaceExtensions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CatalogRaceExtensions_CatalogRaces_RaceIndex",
                        column: x => x.RaceIndex,
                        principalTable: "CatalogRaces",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CatalogSubraces",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    RaceIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    Description = table.Column<string>(type: "text", nullable: false),
                    AbilityBonusesJson = table.Column<string>(type: "text", nullable: false),
                    TraitIndexes = table.Column<string>(type: "text", nullable: false),
                    ChoicesJson = table.Column<string>(type: "text", nullable: true),
                    Resistances = table.Column<string>(type: "text", nullable: false),
                    Speed = table.Column<int>(type: "integer", nullable: true),
                    GrantsJson = table.Column<string>(type: "text", nullable: true),
                    HeightWeightJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSubraces", x => x.Index);
                    table.ForeignKey(
                        name: "FK_CatalogSubraces_CatalogRaces_RaceIndex",
                        column: x => x.RaceIndex,
                        principalTable: "CatalogRaces",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterChoices",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Key = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SelectedJson = table.Column<string>(type: "text", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterChoices", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterChoices_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterClassLevels",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SubclassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    Order = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterClassLevels", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterClassLevels_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterCompanions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    BeastIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    HitPointsCurrent = table.Column<int>(type: "integer", nullable: false),
                    HitPointsMaxOverride = table.Column<int>(type: "integer", nullable: true),
                    Ability = table.Column<string>(type: "character varying(3)", maxLength: 3, nullable: true),
                    Archetype = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    AbilityBonusesJson = table.Column<string>(type: "text", nullable: true),
                    HitDiceRolled = table.Column<int>(type: "integer", nullable: true),
                    HitDiceCount = table.Column<int>(type: "integer", nullable: true),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterCompanions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterCompanions_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterEntities",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CampaignId = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Kind = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    EntityKey = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SourceIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    FormIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Name = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    HitPointsCurrent = table.Column<int>(type: "integer", nullable: false),
                    TemporaryHitPoints = table.Column<int>(type: "integer", nullable: false),
                    FormHitPointsMax = table.Column<int>(type: "integer", nullable: true),
                    Status = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    QuickRepair = table.Column<bool>(type: "boolean", nullable: false),
                    UpdatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    Order = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: true),
                    OrderDistance = table.Column<int>(type: "integer", nullable: true),
                    InstalledJson = table.Column<string>(type: "text", nullable: false),
                    SlotWindowOpen = table.Column<bool>(type: "boolean", nullable: false),
                    TogglesJson = table.Column<string>(type: "text", nullable: false),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterEntities", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterEntities_Campaigns_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "Campaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_CharacterEntities_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterOverrides",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Field = table.Column<string>(type: "character varying(132)", maxLength: 132, nullable: false),
                    Value = table.Column<int>(type: "integer", nullable: false),
                    Note = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterOverrides", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterOverrides_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterProficiencies",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Type = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    Key = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Expertise = table.Column<bool>(type: "boolean", nullable: false),
                    Source = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterProficiencies", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterProficiencies_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterResources",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Key = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Name = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Max = table.Column<int>(type: "integer", nullable: false),
                    Used = table.Column<int>(type: "integer", nullable: false),
                    Recharge = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    IsAuto = table.Column<bool>(type: "boolean", nullable: false),
                    Regain = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    RollDie = table.Column<int>(type: "integer", nullable: true),
                    RollCount = table.Column<int>(type: "integer", nullable: true),
                    RollRest = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: true),
                    RollsJson = table.Column<string>(type: "text", nullable: false, defaultValue: "[]"),
                    RollsPending = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterResources", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterResources_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterSpells",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    SpellIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    IsPrepared = table.Column<bool>(type: "boolean", nullable: false),
                    AlwaysPrepared = table.Column<bool>(type: "boolean", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterSpells", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterSpells_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterSpellSlots",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    Used = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterSpellSlots", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterSpellSlots_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Dnd5eEncounterCombatants",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CampaignId = table.Column<Guid>(type: "uuid", nullable: false),
                    Kind = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: true),
                    CreatureIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Name = table.Column<string>(type: "character varying(80)", maxLength: 80, nullable: false),
                    Initiative = table.Column<int>(type: "integer", nullable: true),
                    InitiativeBonus = table.Column<int>(type: "integer", nullable: false),
                    Attitude = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    PortraitFileId = table.Column<Guid>(type: "uuid", nullable: true),
                    ArmorClass = table.Column<int>(type: "integer", nullable: false),
                    HitPointsMax = table.Column<int>(type: "integer", nullable: false),
                    HitPointsCurrent = table.Column<int>(type: "integer", nullable: false),
                    TemporaryHitPoints = table.Column<int>(type: "integer", nullable: false),
                    SortOrder = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Dnd5eEncounterCombatants", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Dnd5eEncounterCombatants_Characters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Characters",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Dnd5eEncounterCombatants_Dnd5eEncounters_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "Dnd5eEncounters",
                        principalColumn: "CampaignId",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_Dnd5eEncounterCombatants_StoredFiles_PortraitFileId",
                        column: x => x.PortraitFileId,
                        principalTable: "StoredFiles",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.SetNull);
                });

            migrationBuilder.CreateTable(
                name: "CatalogFeatures",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    LocalizedJson = table.Column<string>(type: "text", nullable: false, defaultValue: "{}"),
                    ClassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SubclassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    Description = table.Column<string>(type: "text", nullable: false),
                    Trigger = table.Column<string>(type: "character varying(160)", maxLength: 160, nullable: true),
                    Sound = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: true),
                    ResourceJson = table.Column<string>(type: "text", nullable: true),
                    CompanionJson = table.Column<string>(type: "text", nullable: true),
                    ModifiersJson = table.Column<string>(type: "text", nullable: true),
                    TriggersJson = table.Column<string>(type: "text", nullable: true),
                    CountersJson = table.Column<string>(type: "text", nullable: true),
                    ItemEnhancementJson = table.Column<string>(type: "text", nullable: true),
                    EntityJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    ProvenanceJson = table.Column<string>(type: "text", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogFeatures", x => x.Index);
                    table.ForeignKey(
                        name: "FK_CatalogFeatures_CatalogClasses_ClassIndex",
                        column: x => x.ClassIndex,
                        principalTable: "CatalogClasses",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_CatalogFeatures_CatalogSubclasses_SubclassIndex",
                        column: x => x.SubclassIndex,
                        principalTable: "CatalogSubclasses",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CatalogSubclassLevels",
                columns: table => new
                {
                    Index = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SubclassIndex = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    FeatureIndexes = table.Column<string>(type: "text", nullable: false),
                    GrantsJson = table.Column<string>(type: "text", nullable: true),
                    Source = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CatalogSubclassLevels", x => x.Index);
                    table.ForeignKey(
                        name: "FK_CatalogSubclassLevels_CatalogSubclasses_SubclassIndex",
                        column: x => x.SubclassIndex,
                        principalTable: "CatalogSubclasses",
                        principalColumn: "Index",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "CharacterEntityOccupants",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    EntityId = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    SeatKey = table.Column<string>(type: "character varying(100)", maxLength: 100, nullable: false),
                    SeatIndex = table.Column<int>(type: "integer", nullable: false),
                    Role = table.Column<string>(type: "character varying(16)", maxLength: 16, nullable: false),
                    EnteredAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    AttackAbility = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_CharacterEntityOccupants", x => x.Id);
                    table.ForeignKey(
                        name: "FK_CharacterEntityOccupants_CharacterEntities_EntityId",
                        column: x => x.EntityId,
                        principalTable: "CharacterEntities",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_CharacterEntityOccupants_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_CatalogAbilityScoreMethods_Source",
                table: "CatalogAbilityScoreMethods",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogBackgrounds_Name",
                table: "CatalogBackgrounds",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogBackgrounds_Source",
                table: "CatalogBackgrounds",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogClasses_Name",
                table: "CatalogClasses",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogClasses_Source",
                table: "CatalogClasses",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogClassLevels_ClassIndex_Level",
                table: "CatalogClassLevels",
                columns: new[] { "ClassIndex", "Level" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CatalogClassLevels_Source",
                table: "CatalogClassLevels",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogConditions_Name",
                table: "CatalogConditions",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogConditions_Source",
                table: "CatalogConditions",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogEquipmentCategories_Source",
                table: "CatalogEquipmentCategories",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogFeatures_ClassIndex_Level",
                table: "CatalogFeatures",
                columns: new[] { "ClassIndex", "Level" });

            migrationBuilder.CreateIndex(
                name: "IX_CatalogFeatures_Name",
                table: "CatalogFeatures",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogFeatures_Source",
                table: "CatalogFeatures",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogFeatures_SubclassIndex",
                table: "CatalogFeatures",
                column: "SubclassIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogHitPointModes_Source",
                table: "CatalogHitPointModes",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogItemDescriptionOverrides_ItemIndex",
                table: "CatalogItemDescriptionOverrides",
                column: "ItemIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogLevelChoiceRules_ClassIndex_Level",
                table: "CatalogLevelChoiceRules",
                columns: new[] { "ClassIndex", "Level" });

            migrationBuilder.CreateIndex(
                name: "IX_CatalogLevelChoiceRules_Source",
                table: "CatalogLevelChoiceRules",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogNpcNameTables_Source",
                table: "CatalogNpcNameTables",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogOptionalRules_Source",
                table: "CatalogOptionalRules",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogOptions_SetId",
                table: "CatalogOptions",
                column: "SetId");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogOptions_Source",
                table: "CatalogOptions",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogOptionSets_Source",
                table: "CatalogOptionSets",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogRaceExtensions_RaceIndex",
                table: "CatalogRaceExtensions",
                column: "RaceIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogRaceExtensions_Source",
                table: "CatalogRaceExtensions",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogRaces_Name",
                table: "CatalogRaces",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogRaces_Source",
                table: "CatalogRaces",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogRollTables_SubclassIndex",
                table: "CatalogRollTables",
                column: "SubclassIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSkills_Name",
                table: "CatalogSkills",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSounds_Source",
                table: "CatalogSounds",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSpells_Level",
                table: "CatalogSpells",
                column: "Level");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSpells_Name",
                table: "CatalogSpells",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSpells_Source",
                table: "CatalogSpells",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSpellTags_SpellIndex",
                table: "CatalogSpellTags",
                column: "SpellIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubclasses_ClassIndex",
                table: "CatalogSubclasses",
                column: "ClassIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubclasses_Name",
                table: "CatalogSubclasses",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubclasses_Source",
                table: "CatalogSubclasses",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubclassLevels_Source",
                table: "CatalogSubclassLevels",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubclassLevels_SubclassIndex_Level",
                table: "CatalogSubclassLevels",
                columns: new[] { "SubclassIndex", "Level" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubraces_Name",
                table: "CatalogSubraces",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubraces_RaceIndex",
                table: "CatalogSubraces",
                column: "RaceIndex");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogSubraces_Source",
                table: "CatalogSubraces",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogTraits_Name",
                table: "CatalogTraits",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_CatalogTraits_Source",
                table: "CatalogTraits",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_CharacterChoices_CharacterId_ClassIndex_Key",
                table: "CharacterChoices",
                columns: new[] { "CharacterId", "ClassIndex", "Key" });

            migrationBuilder.CreateIndex(
                name: "IX_CharacterClassLevels_CharacterId_ClassIndex",
                table: "CharacterClassLevels",
                columns: new[] { "CharacterId", "ClassIndex" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterCompanions_CharacterId",
                table: "CharacterCompanions",
                column: "CharacterId");

            migrationBuilder.CreateIndex(
                name: "IX_CharacterEntities_CampaignId",
                table: "CharacterEntities",
                column: "CampaignId");

            migrationBuilder.CreateIndex(
                name: "IX_CharacterEntities_CharacterId",
                table: "CharacterEntities",
                column: "CharacterId");

            migrationBuilder.CreateIndex(
                name: "IX_CharacterEntityOccupants_CharacterId",
                table: "CharacterEntityOccupants",
                column: "CharacterId",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterEntityOccupants_EntityId_SeatKey_SeatIndex",
                table: "CharacterEntityOccupants",
                columns: new[] { "EntityId", "SeatKey", "SeatIndex" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterOverrides_CharacterId_Field",
                table: "CharacterOverrides",
                columns: new[] { "CharacterId", "Field" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterProficiencies_CharacterId_Type_Key",
                table: "CharacterProficiencies",
                columns: new[] { "CharacterId", "Type", "Key" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterResources_CharacterId",
                table: "CharacterResources",
                column: "CharacterId");

            migrationBuilder.CreateIndex(
                name: "IX_CharacterSpells_CharacterId_SpellIndex_ClassIndex",
                table: "CharacterSpells",
                columns: new[] { "CharacterId", "SpellIndex", "ClassIndex" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_CharacterSpellSlots_CharacterId_Level",
                table: "CharacterSpellSlots",
                columns: new[] { "CharacterId", "Level" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eCharacters_LevelGrantedByUserId",
                table: "Dnd5eCharacters",
                column: "LevelGrantedByUserId");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eCreatures_Name",
                table: "Dnd5eCreatures",
                column: "Name");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eCreatures_Source",
                table: "Dnd5eCreatures",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eCreatures_Type",
                table: "Dnd5eCreatures",
                column: "Type");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eEncounterCombatants_CampaignId",
                table: "Dnd5eEncounterCombatants",
                column: "CampaignId");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eEncounterCombatants_CharacterId",
                table: "Dnd5eEncounterCombatants",
                column: "CharacterId");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eEncounterCombatants_PortraitFileId",
                table: "Dnd5eEncounterCombatants",
                column: "PortraitFileId");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eReferenceEntries_Source",
                table: "Dnd5eReferenceEntries",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eRules_Source",
                table: "Dnd5eRules",
                column: "Source");

            migrationBuilder.CreateIndex(
                name: "IX_Dnd5eRules_Title",
                table: "Dnd5eRules",
                column: "Title");

            migrationBuilder.CreateTable(
                name: "LevelGrants",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CampaignId = table.Column<Guid>(type: "uuid", nullable: false),
                    CharacterId = table.Column<Guid>(type: "uuid", nullable: false),
                    Level = table.Column<int>(type: "integer", nullable: false),
                    GrantedByUserId = table.Column<Guid>(type: "uuid", nullable: false),
                    GrantedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false),
                    SeenAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    CompletedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: true),
                    CreatedAt = table.Column<DateTimeOffset>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_LevelGrants", x => x.Id);
                    table.ForeignKey(
                        name: "FK_LevelGrants_Campaigns_CampaignId",
                        column: x => x.CampaignId,
                        principalTable: "Campaigns",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_LevelGrants_Dnd5eCharacters_CharacterId",
                        column: x => x.CharacterId,
                        principalTable: "Dnd5eCharacters",
                        principalColumn: "CharacterId",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_LevelGrants_CampaignId",
                table: "LevelGrants",
                column: "CampaignId");

            migrationBuilder.CreateIndex(
                name: "IX_LevelGrants_CharacterId",
                table: "LevelGrants",
                column: "CharacterId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "LevelGrants");

            migrationBuilder.DropTable(
                name: "CatalogAbilityScoreMethods");

            migrationBuilder.DropTable(
                name: "CatalogBackgrounds");

            migrationBuilder.DropTable(
                name: "CatalogClassLevels");

            migrationBuilder.DropTable(
                name: "CatalogConditions");

            migrationBuilder.DropTable(
                name: "CatalogEquipmentCategories");

            migrationBuilder.DropTable(
                name: "CatalogFeatures");

            migrationBuilder.DropTable(
                name: "CatalogHitPointModes");

            migrationBuilder.DropTable(
                name: "CatalogItemDescriptionOverrides");

            migrationBuilder.DropTable(
                name: "CatalogLevelChoiceRules");

            migrationBuilder.DropTable(
                name: "CatalogNpcNameTables");

            migrationBuilder.DropTable(
                name: "CatalogOptionalRules");

            migrationBuilder.DropTable(
                name: "CatalogOptions");

            migrationBuilder.DropTable(
                name: "CatalogOptionSets");

            migrationBuilder.DropTable(
                name: "CatalogRaceExtensions");

            migrationBuilder.DropTable(
                name: "CatalogRollTables");

            migrationBuilder.DropTable(
                name: "CatalogSkills");

            migrationBuilder.DropTable(
                name: "CatalogSounds");

            migrationBuilder.DropTable(
                name: "CatalogEventSounds");

            migrationBuilder.DropTable(
                name: "CatalogSpells");

            migrationBuilder.DropTable(
                name: "CatalogSpellTags");

            migrationBuilder.DropTable(
                name: "CatalogSubclassLevels");

            migrationBuilder.DropTable(
                name: "CatalogSubraces");

            migrationBuilder.DropTable(
                name: "CatalogTraits");

            migrationBuilder.DropTable(
                name: "CatalogTrinkets");

            migrationBuilder.DropTable(
                name: "CharacterChoices");

            migrationBuilder.DropTable(
                name: "CharacterClassLevels");

            migrationBuilder.DropTable(
                name: "CharacterCompanions");

            migrationBuilder.DropTable(
                name: "CharacterEntityOccupants");

            migrationBuilder.DropTable(
                name: "CharacterOverrides");

            migrationBuilder.DropTable(
                name: "CharacterProficiencies");

            migrationBuilder.DropTable(
                name: "CharacterResources");

            migrationBuilder.DropTable(
                name: "CharacterSpells");

            migrationBuilder.DropTable(
                name: "CharacterSpellSlots");

            migrationBuilder.DropTable(
                name: "Dnd5eCampaignRules");

            migrationBuilder.DropTable(
                name: "Dnd5eCreatures");

            migrationBuilder.DropTable(
                name: "Dnd5eEncounterCombatants");

            migrationBuilder.DropTable(
                name: "Dnd5eReferenceEntries");

            migrationBuilder.DropTable(
                name: "Dnd5eRules");

            migrationBuilder.DropTable(
                name: "CatalogSubclasses");

            migrationBuilder.DropTable(
                name: "CatalogRaces");

            migrationBuilder.DropTable(
                name: "CharacterEntities");

            migrationBuilder.DropTable(
                name: "Dnd5eEncounters");

            migrationBuilder.DropTable(
                name: "CatalogClasses");

            migrationBuilder.DropTable(
                name: "Dnd5eCharacters");
        }
    }
}
