# home database

Source of truth for the home Postgres schema and PowerSync sync rules.

| Path | Purpose |
|---|---|
| `init.sql` | Full current schema (fresh DB bootstrap) |
| `migrations/` | Incremental numbered SQL migrations |
| `powersync.yaml` | PowerSync service config + sync rules |
| `bootstrap.sql` | Role setup (`home` login + replication) |
| `infra.yaml` | Compose ports (PowerSync 8090, PostgREST 3013) |

## Migrations

From this app repo:

```bash
./scripts/migrate.sh --full migrations/001_initial.sql
```
