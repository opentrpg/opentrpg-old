using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Core.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddInspirationAndDesperationPoints : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "DesperationPoints",
                table: "Dnd5eCharacters",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "InspirationPoints",
                table: "Dnd5eCharacters",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            // Inspiration was a yes/no: whoever had it keeps one point.
            migrationBuilder.Sql("UPDATE \"Dnd5eCharacters\" SET \"InspirationPoints\" = 1 WHERE \"Inspiration\";");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "DesperationPoints",
                table: "Dnd5eCharacters");

            migrationBuilder.DropColumn(
                name: "InspirationPoints",
                table: "Dnd5eCharacters");
        }
    }
}
