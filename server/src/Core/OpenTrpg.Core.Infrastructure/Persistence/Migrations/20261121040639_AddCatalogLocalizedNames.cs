using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Core.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddCatalogLocalizedNames : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "ItemTemplates",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "CatalogSubraces",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "CatalogSubclasses",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "CatalogRaces",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "CatalogConditions",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LocalizedNamesJson",
                table: "CatalogClasses",
                type: "text",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "ItemTemplates");

            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "CatalogSubraces");

            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "CatalogSubclasses");

            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "CatalogRaces");

            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "CatalogConditions");

            migrationBuilder.DropColumn(
                name: "LocalizedNamesJson",
                table: "CatalogClasses");
        }
    }
}
