# Database schema and migrations

- Runtime: one `AppDbContext` built from the core configurations plus every system's
  `IModelConfigurator`. Repositories, the unit of work and transactions use only this context.
- Migrations: one migrations-only context per owner, each with its own history table and assembly.
  - `CoreSchemaContext` (core model only), history `__EFMigrationsHistory`, migrations in
    `Core.Infrastructure/Persistence/Migrations`. It knows no system table.
  - `Dnd5eSchemaContext` (core + D&D 5e model, core tables marked `ExcludeFromMigrations`), history
    `__EFMigrationsHistory_Dnd5e`, migrations in `Dnd5e.Infrastructure/Persistence/Migrations`.
    Foreign keys to core tables are created by the 5e migrations; core tables never change there.
  - A new system registers its context with `AddSchemaContext<TContext>(order, historyTable)`; the
    core runs first (order 0).
- Startup (`Database:AutoMigrate`): `SchemaInitializer` refuses a database whose history holds a
  migration the owner does not know (for example a database created before 1.0.0) with one
  message, before any change; otherwise it runs every registered migrator in order. There is no
  upgrade path from before 1.0.0: start with a new database (exports of earlier versions do not
  import either; archive formats start again at version 2).
- Until v1.0.0, schema changes are folded into the two baselines (regenerate them, no new
  migration file).
- `scripts/check-schema.sh` migrates an empty PostgreSQL database and compares columns, defaults,
  indexes and constraints with `server/schema/expected-schema.txt`; `update` rewrites the snapshot
  after a reviewed migration. Pull requests run it plus the `Category=Postgres` tests
  (`SchemaBootstrapTests`: a new database gets both baselines; an unknown history is refused
  untouched. Skipped without `OPENTRPG_TEST_POSTGRES`).
- Migration file names start with the date and `000000`/`000001` (no time of day).
