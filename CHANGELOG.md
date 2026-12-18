# Changelog

Versions follow [Semantic Versioning](https://semver.org/). The version of a build is in the `VERSION` file.

## 0.1.0 (2026-12-17)

The first public release: a Windows 11 debloater where every change can be undone. 190 tweaks in three profiles take out telemetry, Copilot, ads and preinstalled apps; a background check puts them back when a Windows update resets them; and it comes as an installer or a portable exe that updates itself from GitHub.

### Tweaks

- A catalog of 190 tweaks in 10 categories: privacy and telemetry, AI and Copilot, advertising and suggestions, preinstalled apps, Microsoft Edge, Xbox and games, hardware, system, other browsers and interface. The full list is in [docs/catalog.md](docs/catalog.md).
- Three profiles: Safe (34 tweaks), Balanced (87) and Aggressive (109). The other 81 tweaks are in no profile and are switched on one by one.
- Each tweak has a risk label (143 Low, 45 Medium, 2 High) and says how to undo it.
- Quntur never touches WinSxS, Windows Update, Defender, SmartScreen, UAC, WebView2 or XboxService. See [docs/safety.md](docs/safety.md).

### Undo and monitoring

- Before a tweak changes anything, Quntur saves the previous state in `estado.json`. Any tweak can be undone on its own.
- 168 tweaks are fully reversible. The 22 that remove an app say so before they are applied and tell you how to get the app back.
- Quntur adopts the tweaks that are already in place on your system.
- A scheduled task checks at sign-in and after each Windows update and puts back only what Windows reset.
- Inside tweaks that remove several apps, you can keep the ones you use.

### Window

- A native-looking WPF window for Windows 11, with light and dark themes that follow Windows.
- A confirmation dialog lists what will be applied and what will be undone before anything runs.
- A tray icon with a game mode that switches between removing all Xbox components and keeping the minimum that games need.
- A manual **Free RAM** button on the Home page and in the tray menu: it trims the memory apps hold on to, clears the standby list and says how many MB were freed. It never runs on its own, and it rarely speeds anything up.
- A **Before and now** card on the Home page: it measures RAM in use, processes, disk used and the last boot time once by itself and again when you click **Measure now**, then shows the difference.
- Seven languages: English, Spanish, German, French, Italian, Portuguese and Quechua (beta).

### Editions

- `Quntur-setup.exe` installs to `Program Files`, adds Start menu and desktop shortcuts and an uninstall entry, and keeps your data when you update.
- `Quntur-portable.exe` needs no installation and creates no task, tray icon or shortcut.
- The exes are not code-signed yet, so Windows SmartScreen may warn when you run them. Each release lists their SHA256 in `SHA256SUMS.txt`.

### Updates

- The window can check the releases of `InkaNode/quntur` on GitHub, or a local file or folder, verifies the SHA256 against `SHA256SUMS.txt` and never installs without a click. See [docs/updating.md](docs/updating.md).

### Project

- Released under the AGPL-3.0.
- README, documentation, brand graphics and a generated catalog page.
