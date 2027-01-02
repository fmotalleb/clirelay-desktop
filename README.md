# CLIRelay Companion

A Flutter desktop client for CLIRelay portal users on Linux and Windows. Companion connects directly to the deployment you enter. It runs polling, storage and notifications in its own process. You can use monitoring without installing Codex.

## Getting started

1. Download a package from [GitHub Releases](https://github.com/fmotalleb/clirelay-desktop/releases). Choose the AMD64 `.deb` for Debian or Ubuntu, the unsigned Windows MSI for all users, or the Windows EXE for your own account. For [local development](docs/build.md), run `flutter run -d linux` or `flutter run -d windows` from a prepared checkout.
2. Enter your HTTPS portal address, username and password. Clear **Save session in system keyring** for a session-only login. HTTP requires confirmation because the network can see credentials and usage.
3. Check your account and choose an active API key. The model picker automatically requests the key's secret and passes it to the deployment's model gateway. The list suggests the newest model. Copying or revealing a secret requires separate confirmation. Clipboard managers may retain copies.
4. Set the monitoring interval, alert threshold, login and tray preferences. Defaults are five minutes and 15%. The Overview shows the lowest remaining account allowance, including account model rules. Key limits appear separately. Missing reset times mean the server supplied no countdown.
5. Use **Activity** to review recovery, configuration, update and notification events. Use **Quit Companion** in Settings or **Quit** in the tray to stop monitoring.

With **Background monitoring** and **Minimize to tray on close** enabled, closing the window hides it if the tray is available. On Windows, click the CLIRelay icon in the notification area to reopen the window. Check the hidden icons menu if needed. Right-click the icon and choose **Quit** to stop Companion. On Linux a StatusNotifier host is required, for example the GNOME AppIndicator extension. Without one, minimize to the taskbar to keep monitoring. Launching again activates the existing window on a normal desktop session. Notifications depend on OS permissions and desktop support for actions.

### Reading the quota icon

The colored fill in the CLIRelay logo shows the lowest remaining account quota in 5% steps. It turns yellow at 25%, orange below 20% and red below 10%, using the exact percentage before rounding. An empty red outline means the quota is exhausted. The notification threshold is independent.

Look for the icon in the system tray or on the running app’s taskbar button. Some desktops, especially Wayland docks and pinned launchers, always show the installed app icon. Signed-out, paused, unavailable and stale states keep their status icons.

## Updates

Companion checks [GitHub Releases](https://github.com/fmotalleb/clirelay-desktop/releases) on launch and every 12 hours, even before sign-in or while minimized. A newer compatible release appears in a banner with release notes and a **Download** button. The app sends one desktop notification per version and installer digest when update alerts are enabled.

Choose **Download** to fetch the installer. After SHA-256 verification, choose **Install update** and confirm to launch the system installer. No download or installation starts automatically. Open **Settings → About** to disable automatic checks, check manually, change the trusted feed or opt into prereleases. Notification preferences are independent of checking.

## Clients

The **Clients** section supports Codex CLI, Codex Desktop and OpenCode.

### OpenCode

Open **Clients** → **OpenCode** and choose **Set up OpenCode** or **Update OpenCode**. Choose an active API key and the form loads the available models from that key's OpenAI-compatible `/v1/models` endpoint. Applying setup writes the provider endpoint and the complete model list to OpenCode's global `opencode.json` or `opencode.jsonc` configuration while preserving its other settings. Run **Update OpenCode** again whenever the relay model list changes.

The provider uses `CLIRELAY_API_KEY` so the key is not stored in OpenCode's configuration. Choose User environment to let Companion manage the variable, or Manage environment myself to set it before starting OpenCode.

### Codex

Open **Clients** → **Codex** and choose **Set up Codex** or **Set up again**. The form automatically loads the models available to the selected key. Applying setup writes that list to a Codex model catalog. CLI mode sets it on the named profile, Desktop sets it in the shared root configuration, and Both sets it in both places. To update the Codex catalog after the gateway list changes, run setup again. Choosing a different key or model here leaves the dashboard selection unchanged.

The provider and profile default to `clirelay`. Companion reuses an existing provider when its relay endpoint and authentication settings match the standard setup. The preview identifies the provider and its settings stay intact. If the provider is incompatible or a CLI profile is already taken, the form suggests a free name such as `clirelay-2`. Use the profile name shown in the form when running the CLI, for example `codex --profile clirelay-2`.

Review the provider, model, environment scope and replacement warning before confirming. Switching a selection in Companion does not rewrite Codex. A saved integration remains independent of the portal session.

* **Restore previous settings** removes Companion’s changes and brings back the settings from before the first setup, even after multiple reconfigurations. Use this before changing environment scope.
* **Restore Codex defaults** removes the Companion integration if present and clears the root `model`, `model_provider`, `model_catalog_json`, `profile` and `openai_base_url` overrides. It also works on manually configured files. Other providers, named profiles, projects, sign-in data and unrelated settings are preserved.

Both options show a preview and save a private backup when confirmed. If Companion managed the environment variable, both restore its original value. Neither requires an active relay key.

* **User environment** writes `CLIRELAY_API_KEY` in a mode-0600 Linux `$XDG_CONFIG_HOME/environment.d/90-clirelay.conf` file or the Windows user environment. Other processes under your account can read it.
* **Machine-wide** can expose the key to all users. Linux uses PolicyKit to update an existing regular `/etc/environment`. On Windows this option requires a process explicitly launched with administrator privileges. Only use it if necessary.
* **Manage environment myself** leaves the variable untouched. Use this with an existing secret injector or if the keyring is unavailable.

Restart Codex and sign out and back in to reload persistent variables. Linux environment.d applies to systemd user services. Some shells and graphical sessions use separate startup environments. Check that your launcher imports the user environment without printing the key. Conflicting variables in shell startup files, other drop-ins or Windows scopes can take precedence.

## Privacy and recovery

The system keyring holds session credentials and, when required, the previous Codex variable for restoration. Passwords are never persisted. SQLite contains usage, identifiers, preferences, alert suppression, integration metadata and up to 300 local activity entries. This database relies on user-directory permissions. Use disk encryption on shared devices. Sign-out deletes the session and scoped snapshot, selection, setup and suppression data. Device preferences, sanitized activity, backups and any retained Codex integration survive. Clear activity separately. A failed credential removal requires unlocking the keyring and retrying.

See [architecture and recovery](docs/architecture.md), [HTTP contract](docs/api.md), and [building and packaging](docs/build.md). No compatible published release or live deployment is required for the test suite.
