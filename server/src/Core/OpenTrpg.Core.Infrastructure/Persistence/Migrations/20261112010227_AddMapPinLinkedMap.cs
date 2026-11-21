using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Core.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddMapPinLinkedMap : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "LinkedMapId",
                table: "MapPins",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_MapPins_LinkedMapId",
                table: "MapPins",
                column: "LinkedMapId");

            migrationBuilder.AddForeignKey(
                name: "FK_MapPins_Maps_LinkedMapId",
                table: "MapPins",
                column: "LinkedMapId",
                principalTable: "Maps",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_MapPins_Maps_LinkedMapId",
                table: "MapPins");

            migrationBuilder.DropIndex(
                name: "IX_MapPins_LinkedMapId",
                table: "MapPins");

            migrationBuilder.DropColumn(
                name: "LinkedMapId",
                table: "MapPins");
        }
    }
}
