# Database schema and migrations

- Runtime: one `AppDbContext` built from the core configurations plus every system's
  `IModelConfigurator`. Repositories, the unit of work and transactions use only this context.
- Migrations: one migrations-only context per owner, each with its own history table and assembly.
  - `CoreSchemaContext` (core model only), history `__EFMigrationsHistory`, migrations in
    `Core.Infrastructure/Persistence/Migrations`. It knows no system table.
  - `Dnd5eSchemaContext` (core + D&D 5e model, core tables marked `ExcludeFromMigrations`), history
    `__EFMigrationsHistory_Dnd5e`, migrations in `Dnd5e.Infrastructure/Persistence/Migrations`.
    Foreign keys to core tables are created by the 5e migrations; core tables never change there.
  - A new system registers its context with `AddSchemaContext<TContext>(order, historyTable,
    baselineMigrationId)`; the core runs first (order 0).
- Startup (`Database:AutoMigrate`): `SchemaInitializer` runs the legacy bootstrap, then every
  registered migrator in order.
- Legacy bootstrap (one time): a database whose only history is the pre-1.0 core history at its
  last migration (`20261203000000_AddUserPreferredLanguage`) gets that history replaced by the
  baselines of every registered owner, in one transaction, without running them. Any other
  pre-1.0 state stops the start with a message. Columns, indexes and constraints of a bootstrapped
  database equal a fresh one; only some defaults left by old add-column migrations remain.
- `scripts/check-schema.sh` migrates an empty PostgreSQL database and compares columns, defaults,
  indexes and constraints with `server/schema/expected-schema.txt`; `update` rewrites the snapshot
  after a reviewed migration. Pull requests run it plus the `Category=Postgres` tests
  (`SchemaBootstrapTests`, skipped without `OPENTRPG_TEST_POSTGRES`).
- Migration file names start with the date and `000000`/`000001` (no time of day).
