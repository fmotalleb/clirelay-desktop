# Building and packaging

Use stable Flutter 3.50.4 with Dart 3.14.4 and a native desktop compiler. Run `flutter doctor -v` to check the host. Dependencies and generated Dart sources are committed. The first build needs package access and downloads the SQLite native library with a package-pinned digest. The desktop plugins also compile native C++ code. Allow several minutes.

## Linux

On Ubuntu 26.04 or a comparable Debian system, install build dependencies and run from the repository root.

```sh
sudo apt-get install python3 binutils clang cmake ninja-build pkg-config libgtk-3-dev libxi-dev libx11-dev libsecret-1-dev libnotify-dev libayatana-appindicator3-dev
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build linux --release --no-pub
bash packaging/linux/build.sh
```

If CMake reports an include path under a deleted temporary directory such as `/tmp/relay-deps`, remove the generated `build/linux` directory and rerun the build. The project also invalidates stale libsecret pkg-config cache entries during reconfiguration. The `libsecret-1-dev` package must still be installed on the host.

Use the same package for Debian and Ubuntu. Install with `sudo apt install ./build/packages/clirelay-companion-linux-amd64.deb` on AMD64. The package installs the Flutter bundle in /opt/clirelay-companion and a desktop launcher. Use an unlocked Secret Service keyring and a session D-Bus. A deb-compatible graphical package handler is needed for the in-app install action. The packaging script reads the version from the built app and the minimum glibc version from its binaries. Building on a newer distribution can make local packages incompatible with older hosts.

### Linux tray restore check

Run this check on Wayland and X11 with a StatusNotifier host. Sign in and enable **Background monitoring** and **Minimize to tray on close**.

1. Close the window and choose **Open dashboard** from the tray. Overview should render without resizing the window.
2. Open **Settings**, close again and activate the tray icon. Confirm that Overview renders and the sidebar responds.
3. Close once more and launch Companion again. Check that the existing window returns with its content visible and only one tray icon remains. Choose **Quit** from the tray to exit.

## Windows

Use Windows with Visual Studio Desktop development with C++, the Windows SDK, Flutter, .NET 8 and WiX 5.0.2. Inno Setup 6 also builds the per-user EXE. Ensure the target has the matching Microsoft Visual C++ runtime.

```powershell
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build windows --release --no-pub
dotnet tool install --global wix --version 5.0.2
.\packaging\windows\build.ps1
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" packaging\windows\companion.iss
```

Choose one installer under `build/packages`. The MSI installs for all users in Program Files and requires administrator approval. The EXE installs for the current user. Both add a Start menu shortcut. Neither requires a signing key or product key. Windows may warn about an unknown publisher. Quit Companion before upgrading and uninstall the prior format before switching formats. Disable launch at login before uninstalling and restore any managed Codex settings you no longer need.

## Tagged releases

The [Desktop workflow](../.github/workflows/desktop.yml) analyzes, tests and packages AMD64 builds for branch pushes, pull requests and manual runs. The [Release workflow](../.github/workflows/release.yml) reuses it on every tag push. Pushing a new tag on a commit that contains the workflow starts publication. Existing tags are not replayed.

* Prefer a stable version such as `v1.2.3` or `1.2.3`. Use `v1.2.3-rc.1` for prereleases. The workflow sets the app version in its temporary checkout. Choose a version higher than the installed app version to trigger updates.
* Windows Installer uses the numeric major, minor and patch fields, limited to 255, 255 and 65535. It permits upgrades within a single numeric version for prereleases. Debian uses `~` before prerelease suffixes. Other tag names use the pubspec version and publish as prereleases. The updater skips non-version tags.
* CI checks MSI installation and removal on Windows. It builds the Debian package on Ubuntu 26.04 and checks installation, library resolution and removal in Debian 13 and Ubuntu 26.04 containers.
* After the checks pass, the publishing job uses the built-in GitHub token with repository contents write access. It creates a release for the existing tag with generated notes, three installers and `SHA256SUMS`. No personal token or signing secrets are required. The workflow leaves an already published release intact.

Regenerate after model or schema changes with `dart run build_runner build`, then `dart format lib test`. Run tests and builds sequentially within a checkout because they share Flutter's native asset staging area.

## Release contract

Startup, periodic and manual checks read https://api.github.com/repos/fmotalleb/clirelay-desktop/releases by default. The repository and its release assets must be publicly accessible. GitHub Actions artifacts alone are invisible to this API. The checker picks the highest eligible semantic version in the returned page, skipping drafts and excluding prereleases by default. An alternate trusted HTTPS endpoint can serve a GitHub-compatible JSON array or a single release such as GitHub's /releases/latest response. It must supply a semantic tag_name (optional leading v), draft and prerelease flags, body for notes and assets with name, browser_download_url and digest. The digest must have the form `sha256:<64 lowercase hex digits>`. Use these names for compatible assets.

| Platform | AMD64 | ARM64 |
| --- | --- | --- |
| Linux | clirelay-companion-linux-amd64.deb | clirelay-companion-linux-arm64.deb |
| Windows EXE | clirelay-companion-windows-amd64.exe | clirelay-companion-windows-arm64.exe |
| Windows MSI | clirelay-companion-windows-amd64.msi | Unsupported |

The workflow builds AMD64 only. MSI installs include `msi-install.txt` next to the executable so the updater selects the MSI and opens it with Windows Installer. Existing EXE installations continue to request EXE releases. The feed is a trust boundary since it supplies both the binary and checksum. SHA-256 validates integrity but cannot authenticate a compromised provider. The application uses an isolated HTTP client, permits only HTTPS artifact redirects, verifies a staged download, and checks it again before launching the system installer on confirmation. Missing assets or hashes prevent installation. A failed download leaves the running installation intact. No public release is assumed.
