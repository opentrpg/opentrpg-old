using OpenTrpg.Systems.Dnd5e.Infrastructure.Persistence;
using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using OpenTrpg.Core.Application.Abstractions;
using OpenTrpg.Core.Application.Users;
using OpenTrpg.Core.Infrastructure.Persistence;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.Extensions.Logging;

namespace OpenTrpg.Core.Api.Tests;

public class ApiFactory : WebApplicationFactory<Program>
{
    public const string AdminEmail = "admin@example.com";
    public const string AdminPassword = "admin-password-1234";

    public const string DefaultPublicUrl = "https://trpg.example.com";

    public static IReadOnlyList<IModelConfigurator> ModelConfigurators { get; } = [new Dnd5eModelConfigurator()];

    private readonly SqliteConnection _connection;
    private readonly string _filesRoot = Path.Combine(Path.GetTempPath(), $"dnd-tests-{Guid.NewGuid():N}");
    private readonly SemaphoreSlim _adminLock = new(1, 1);
    private bool _adminCreated;

    public ApiFactory()
    {
        _connection = new SqliteConnection("DataSource=:memory:");
        _connection.Open();

        using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>().UseSqlite(_connection).Options, ModelConfigurators);
        db.Database.EnsureCreated();
    }

    public FakeEmailSender Emails { get; } = new();

    public LogCapture Logs { get; } = new();

    protected virtual bool CreateInitialAdmin => true;

    protected virtual bool SeedCatalog => false;

    protected virtual bool RunReminderDispatcher => false;

    protected virtual int MaxUploadMegabytes => 200;

    protected virtual string PublicUrl => DefaultPublicUrl;

    protected virtual bool RelaxLoginRateLimits => true;

    protected virtual string RemoteIpAddress => "127.0.0.1";

    public string FilesRoot => _filesRoot;

    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Testing");
        builder.UseSetting("Database:AutoMigrate", "false");
        builder.UseSetting("App:PublicUrl", PublicUrl);
        builder.UseSetting("Reminders:Enabled", RunReminderDispatcher ? "true" : "false");
        builder.UseSetting("Reminders:PollSeconds", "1");
        builder.UseSetting("Catalog:SeedOnStartup", SeedCatalog ? "true" : "false");
        builder.UseSetting("FileStorage:RootPath", _filesRoot);
        builder.UseSetting("FileStorage:MaxUploadMegabytes", MaxUploadMegabytes.ToString(System.Globalization.CultureInfo.InvariantCulture));
        builder.UseSetting("Jwt:Secret", "test-only-secret-that-is-long-enough-0123456789");
        if (RelaxLoginRateLimits)
        {
            builder.UseSetting("RateLimits:Login:PermitLimit", "100000");
            builder.UseSetting("RateLimits:LoginAccount:PermitLimit", "100000");
        }

        builder.ConfigureLogging(logging => logging.AddProvider(Logs));

        builder.ConfigureTestServices(services =>
        {
            services.RemoveAll<DbContextOptions<AppDbContext>>();
            services.RemoveAll<IDbContextOptionsConfiguration<AppDbContext>>();
            services.AddDbContext<AppDbContext>(options => options.UseSqlite(_connection));

            services.RemoveAll<IEmailSender>();
            services.AddSingleton<IEmailSender>(Emails);

            services.AddSingleton<IStartupFilter>(new RemoteIpStartupFilter(IPAddress.Parse(RemoteIpAddress)));
        });
    }

    public async Task WithDbAsync(Func<AppDbContext, Task> action)
    {
        using var scope = Services.CreateScope();
        await action(scope.ServiceProvider.GetRequiredService<AppDbContext>());
    }

    public async Task EnsureInitialAdminAsync()
    {
        await _adminLock.WaitAsync();
        try
        {
            if (CreateInitialAdmin && !_adminCreated)
            {
                var response = await CreateClient().PostAsJsonAsync(
                    "/api/v1/setup/admin",
                    new { email = AdminEmail, displayName = "Administrador", password = AdminPassword });
                Assert.Equal(HttpStatusCode.Created, response.StatusCode);
                _adminCreated = true;
            }
        }
        finally
        {
            _adminLock.Release();
        }
    }

    public async Task<HttpClient> CreateAdminClientAsync()
    {
        await EnsureInitialAdminAsync();
        var client = CreateClient();
        var auth = await client.LoginAsync(AdminEmail, AdminPassword);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        return client;
    }

    public async Task<TestUser> CreateUserAsync(string role = "User")
    {
        var admin = await CreateAdminClientAsync();
        var email = $"user-{Guid.NewGuid():N}@example.com";
        var response = await admin.PostAsJsonAsync("/api/v1/admin/users", new { email, displayName = "Test User", role });
        Assert.Equal(HttpStatusCode.Created, response.StatusCode);
        var user = (await response.Content.ReadFromJsonAsync<UserDto>())!;

        var password = $"pw-{Guid.NewGuid():N}";
        var set = await CreateClient().PostAsJsonAsync(
            "/api/v1/auth/password/set",
            new { token = Emails.LastTokenSentTo(email), password });
        Assert.Equal(HttpStatusCode.NoContent, set.StatusCode);

        return new TestUser(user, password);
    }

    public async Task<HttpClient> CreateClientForAsync(TestUser user)
    {
        var client = CreateClient();
        var auth = await client.LoginAsync(user.Email, user.Password);
        client.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", auth.AccessToken);
        return client;
    }

    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
        if (disposing)
        {
            _connection.Dispose();
            _adminLock.Dispose();
            try
            {
                Directory.Delete(_filesRoot, recursive: true);
            }
            catch (DirectoryNotFoundException)
            {
            }
        }
    }
}

public sealed class CatalogApiFactory : ApiFactory
{
    protected override bool SeedCatalog => true;
}

[CollectionDefinition(Name)]
public sealed class CatalogCollection : ICollectionFixture<CatalogApiFactory>
{
    public const string Name = "Catalog";
}
