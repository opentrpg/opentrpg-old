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
    baselineMigrationId, preReleaseCatchUp)`; the core runs first (order 0).
- Startup (`Database:AutoMigrate`): `SchemaInitializer` runs the legacy bootstrap, then every
  registered migrator in order.
- Legacy bootstrap (one time): a database whose history is the pre-1.0 core history and contains
  the last migration of the last public release (`20261202123752_AddInspirationAndDesperationPoints`)
  is brought to the baselines in one transaction: every owner's pre-release catch-up steps run in
  order, then the old history is replaced by the baseline rows, without running the baselines.
  Any other pre-1.0 state stops the start with a message.
- Pre-release catch-up (`CorePreReleaseCatchUp`, `Dnd5ePreReleaseCatchUp`): ordered, idempotent SQL
  that turns a public-release database into the baseline schema (today: `Users.PreferredLanguage`
  and dropping the defaults left by old add-column migrations). Until v1.0.0, every schema change
  is folded into the baselines (regenerate them, no new migration file) and added here as a step.
- `server/schema/public-release-schema.sql` is the schema of the last public release (with its
  history). `SchemaBootstrapTests` loads it, starts the bootstrap twice and compares the result
  with `server/schema/expected-schema.txt`.
- `scripts/check-schema.sh` migrates an empty PostgreSQL database and compares columns, defaults,
  indexes and constraints with `server/schema/expected-schema.txt`; `update` rewrites the snapshot
  after a reviewed migration. Pull requests run it plus the `Category=Postgres` tests
  (`SchemaBootstrapTests`, skipped without `OPENTRPG_TEST_POSTGRES`).
- Migration file names start with the date and `000000`/`000001` (no time of day).
