namespace OpenTrpg.Core.Api.Tests.Schema;

public sealed class PostgresFactAttribute : FactAttribute
{
    public const string ConnectionVariable = "OPENTRPG_TEST_POSTGRES";

    public PostgresFactAttribute()
    {
        if (string.IsNullOrWhiteSpace(Environment.GetEnvironmentVariable(ConnectionVariable)))
        {
            Skip = $"Set {ConnectionVariable} to a PostgreSQL connection string to run the PostgreSQL tests.";
        }
    }
}
