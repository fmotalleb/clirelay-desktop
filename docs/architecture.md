# Architecture and recovery

## Ownership

The composition root in `lib/app/di` creates a GetIt instance, Clock, database, platform services, repositories and device-scoped settings and activity BLoCs. UpdateBloc lives above authentication so the timer, download progress and verified installer survive session changes. Update requests run sequentially, and periodic checks skip an active transfer or staged installer. The last successful update notification identity is stored in the device scope. The authenticated workspace owns the router, polling, key/model selection and Codex BLoCs. Tearing it down closes subscriptions and timers. AuthBloc listens to a portal failure stream and invalidates credentials on terminal failures. A client generation check rejects late responses and Dio cancellation terminates the old session. Keyring writes are serialized so logout runs after any rotation.

QuotaBloc owns the monitoring schedule. A droppable handler runs the independent summary, account and key requests together. Cached snapshots display immediately as stale. Failure retains the prior snapshot. A completion schedules one new timer with exponential backoff and jitter, capped at 30 minutes unless Retry-After is longer. Resume and the local countdown clock check whether polling is overdue. Manual refresh works while paused. KeysBloc serializes selection and explicit model discovery. Existing unavailable selections stay visible until changed.

The normalization engine operates on decoded data without Flutter. Freezed value objects and JSON serializers form the cache boundary. Activity and notification services consume observations via workspace listeners. Suppression tracks scope, key ID, rule ID, metric and window across restarts. A low alert fires strictly below the threshold. Recovery rearms it. Exhaustion has its own transition. Suppression records observation even when delivery is muted or fails.

NativeDesktop encapsulates the window and tray plugin compatibility adapters, startup registration, Windows notifications and Linux freedesktop notifications over D-Bus. GTK application activation and a Windows session mutex implement single-instance launch. macOS would require a runner, platform implementations and packaging. Material localization delegates are installed. Current application copy is English.

## Storage

Drift schema version 1 creates the documents table with a composite scope/name primary key and JSON payload. The application support directory holds companion.sqlite with secure deletion enabled. Account scope is derived from normalized origin, deployment path and user ID. Application and Codex records have separate scopes. Future incompatible changes must increment schemaVersion, implement onUpgrade and exercise opening an older database. Never persist raw API bodies.

CodexFiles resolves CODEX_HOME or the user's .codex directory. It parses TOML before and after patching and limits edits to marked blocks and simple root string assignments. Occupied provider/profile names, ambiguous assignments, malformed or symlinked files and edited managed sections can block writes. Inspect changes manually or choose unused names. Files use same-directory temporary storage, flush and rename. The final pre-write comparison detects ordinary concurrent edits. Avoid editing the file during application.

Each apply or restore saves config.toml.<timestamp>.bak. A private .clirelay-<timestamp>.json sidecar describes the managed block and replaced root lines. Keep these files private because an original configuration may contain unrelated secrets. SQLite tracks the backup name, hashes and nonsecret selection metadata. Restoration removes only recognized content and preserves unrelated later tables. Manual changes to the variable block restoration. The application attempts rollback on normal configuration or metadata write errors. The filesystem, keyring, environment and database cannot share a crash-atomic transaction. After an interruption, compare the latest backup, current file, managed sidecar and environment before retrying. Never replace a user's entire configuration blindly.

## Verification boundaries

Tests use a loopback HTTP fixture, temporary files, injected clocks, memory credential and environment adapters, Drift databases and mocked desktop services. The suite never installs an update or writes real Codex settings. Native keyrings, platform tray hosts, clicks, login startup, elevated changes and compatibility with a specific deployment require tests on the target desktop.

The initial Linux AMD64 package was also exercised after extraction on Debian in Xvfb with a temporary home directory, private session bus, disposable GNOME keyring and loopback test server. A second launch returned to the existing instance. Login, default key selection, account and key quotas, and restart without a second login succeeded. This smoke check did not install system packages or use a real relay account.
