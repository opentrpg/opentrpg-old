using OpenTrpg.Systems.Dnd5e.Infrastructure.Catalog;
using OpenTrpg.Tools.PackValidator;

namespace OpenTrpg.Systems.Dnd5e.Api.Tests.ContentPacks;

public sealed class PackValidatorCommandTests : IDisposable
{
    private readonly string _directory = Directory.CreateTempSubdirectory("pack-validate-").FullName;

    public void Dispose() => Directory.Delete(_directory, recursive: true);

    [Fact]
    public async Task A_valid_pack_with_its_required_pack_exits_with_zero()
    {
        var (code, output, _) = await RunAsync(File("extra.json", StandalonePackValidatorTests.ExtraPack), "--requires", File("base.json", StandalonePackValidatorTests.BasePack));

        Assert.Equal(PackValidatorCommand.Valid, code);
        Assert.EndsWith("extra.json: valid.", output.Trim(), StringComparison.Ordinal);
    }

    [Fact]
    public async Task The_srd_base_pack_validates_as_the_base_pack()
    {
        using var reader = new StreamReader(SrdBasePack.Open());
        var (code, output, _) = await RunAsync(File("srd.json", await reader.ReadToEndAsync()));

        Assert.True(code == PackValidatorCommand.Valid, output);
    }

    [Fact]
    public async Task An_invalid_pack_prints_each_error_with_its_path_and_exits_with_one()
    {
        var (code, output, _) = await RunAsync(File("roto.json", StandalonePackValidatorTests.InvalidPack));

        Assert.Equal(PackValidatorCommand.Invalid, code);
        var lines = output.Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
        Assert.Contains("releasedOn: Invalid date; use YYYY-MM-DD.", lines);
        Assert.Contains("spells[0].level: Must be between 0 and 9.", lines);
    }

    [Fact]
    public async Task An_invalid_required_pack_is_reported_with_its_file()
    {
        var broken = File("roto.json", StandalonePackValidatorTests.InvalidPack);
        var (code, output, _) = await RunAsync(File("base.json", StandalonePackValidatorTests.BasePack), "--requires", broken);

        Assert.Equal(PackValidatorCommand.Invalid, code);
        Assert.Contains($"{broken}: releasedOn: Invalid date; use YYYY-MM-DD.", output, StringComparison.Ordinal);
    }

    [Fact]
    public async Task Usage_and_missing_files_exit_with_two()
    {
        Assert.Equal(PackValidatorCommand.UsageError, (await RunAsync()).Code);
        Assert.Equal(PackValidatorCommand.UsageError, (await RunAsync("a.json", "b.json")).Code);
        Assert.Equal(PackValidatorCommand.UsageError, (await RunAsync("a.json", "--strict")).Code);
        var (code, _, error) = await RunAsync(Path.Combine(_directory, "missing.json"));
        Assert.Equal(PackValidatorCommand.UsageError, code);
        Assert.Contains("missing.json: file not found.", error, StringComparison.Ordinal);
    }

    [Fact]
    public async Task The_schema_option_writes_the_generated_schema()
    {
        var target = Path.Combine(_directory, "schema.json");

        Assert.Equal(PackValidatorCommand.Valid, (await RunAsync("--schema", target)).Code);
        Assert.Equal(StandalonePackSchema.Generate(), await System.IO.File.ReadAllTextAsync(target));
        Assert.Equal(StandalonePackSchema.Generate(), (await RunAsync("--schema")).Output);
    }

    private string File(string name, string json)
    {
        var path = Path.Combine(_directory, name);
        System.IO.File.WriteAllText(path, json);
        return path;
    }

    private static async Task<(int Code, string Output, string Error)> RunAsync(params string[] args)
    {
        using var output = new StringWriter();
        using var error = new StringWriter();
        var code = await PackValidatorCommand.RunAsync(args, output, error);
        return (code, output.ToString(), error.ToString());
    }
}
