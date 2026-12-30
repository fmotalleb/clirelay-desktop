# Building and packaging

Use stable Flutter 3.50.4 with Dart 3.14.4 and a native desktop compiler. Run `flutter doctor -v` to check the host. Dependencies and generated Dart sources are committed. The first build needs package access and downloads the SQLite native library with a package-pinned digest. The desktop plugins also compile native C++ code. Allow several minutes.

## Linux

On Ubuntu 24.04 or a comparable Debian system, install build dependencies and run from the repository root.

```sh
sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev libxi-dev libx11-dev libsecret-1-dev libnotify-dev libayatana-appindicator3-dev
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build linux --release --no-pub
bash packaging/linux/build.sh
```

Install with `sudo apt install ./build/packages/clirelay-companion-linux-amd64.deb` on AMD64. The package installs the Flutter bundle in /opt/clirelay-companion and a desktop launcher. Use an unlocked Secret Service keyring and a session D-Bus. A deb-compatible graphical package handler is needed for the in-app install action. Build on the oldest supported distribution and test the package there, since a newer glibc can make binaries incompatible with older hosts.

## Windows

Use Windows with Visual Studio Desktop development with C++, the Windows SDK, Flutter and Inno Setup 6. Ensure the target has the matching Microsoft Visual C++ runtime.

```powershell
flutter pub get --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub
flutter build windows --release --no-pub
& "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe" packaging\windows\companion.iss
```

The installer under build/packages installs per user and creates a Start menu shortcut. Quit Companion before replacing files. Disable launch at login before uninstalling and restore any managed Codex settings you no longer need. Windows signing is a separate release operation.

## Targets and CI

The workflow analyzes, tests, builds and uploads AMD64 installers for Linux and Windows. ARM64 needs a supported Flutter toolchain, runner and native libraries. On Linux use an ARM64 host for the same script. On Windows build with `--target-platform windows-arm64` where available and pass `/DTarget=arm64` to ISCC. Verify all plugins and the installer on real hardware before distributing. The CI workflow does not publish releases.

Regenerate after model or schema changes with `dart run build_runner build`, then `dart format lib test`. Run tests and builds sequentially within a checkout because they share Flutter's native asset staging area.

## Release contract

Startup, periodic and manual checks read https://api.github.com/repos/fmotalleb/clirelay-desktop/releases by default. The repository and its release assets must be publicly accessible. GitHub Actions artifacts alone are invisible to this API. Publish the installers as assets of the matching GitHub release. The checker picks the highest eligible semantic version in the returned page, skipping drafts and excluding prereleases by default. An alternate trusted HTTPS endpoint can serve a GitHub-compatible JSON array or a single release such as GitHub's /releases/latest response. It must supply a semantic tag_name (optional leading v), draft and prerelease flags, body for notes and assets with name, browser_download_url and digest. The digest must have the form `sha256:<64 lowercase hex digits>`. Use these names for compatible assets.

| Platform | AMD64 | ARM64 |
| --- | --- | --- |
| Linux | clirelay-companion-linux-amd64.deb | clirelay-companion-linux-arm64.deb |
| Windows | clirelay-companion-windows-amd64.exe | clirelay-companion-windows-arm64.exe |

Bump the pubspec version and match it to the release tag. Test and sign the final packages before publishing and compute checksums after signing. The feed is a trust boundary since it supplies both the binary and checksum. SHA-256 validates integrity but cannot authenticate a compromised provider. The application uses an isolated HTTP client, permits only HTTPS artifact redirects, verifies a staged download, and checks it again before launching the system installer on confirmation. Missing assets or hashes prevent installation. A failed download leaves the running installation intact. No public release is assumed.
