using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Core.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddEncounters : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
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
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "Dnd5eEncounterCombatants");

            migrationBuilder.DropTable(
                name: "Dnd5eEncounters");
        }
    }
}
