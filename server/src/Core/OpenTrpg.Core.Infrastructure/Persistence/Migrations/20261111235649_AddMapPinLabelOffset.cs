using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace OpenTrpg.Core.Infrastructure.Persistence.Migrations
{
    /// <inheritdoc />
    public partial class AddMapPinLabelOffset : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<double>(
                name: "LabelDx",
                table: "MapPins",
                type: "double precision",
                nullable: true);

            migrationBuilder.AddColumn<double>(
                name: "LabelDy",
                table: "MapPins",
                type: "double precision",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "LabelDx",
                table: "MapPins");

            migrationBuilder.DropColumn(
                name: "LabelDy",
                table: "MapPins");
        }
    }
}
