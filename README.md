<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/banner-dark.svg">
    <img src="docs/img/banner.svg" alt="Quntur: Windows 11, quieter. Every change undoable." width="100%">
  </picture>
</p>

<p align="center">
  A Windows 11 debloat and tuning app with a native-looking window,<br>
  a catalog of 197 tweaks and an undo for every one of them.
</p>

<p align="center">
  <a href="https://github.com/InkaNode/quntur/releases/latest"><img src="https://img.shields.io/github/v/release/InkaNode/quntur?color=E0A94A&labelColor=15171C" alt="Latest release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-AGPL--3.0-E0A94A?labelColor=15171C" alt="License: AGPL-3.0"></a>
  <img src="https://img.shields.io/badge/Windows-11-2FBFCC?labelColor=15171C" alt="Windows 11">
  <img src="https://img.shields.io/badge/PowerShell-5.1-2FBFCC?labelColor=15171C" alt="PowerShell 5.1">
</p>

> *Quntur* is a variant of *kuntur*, the Quechua word for condor, spelled with a Q for the brand. The logo is a Q that opens at the bottom to let out the three feathers of a condor's wingtip.
> Quntur watches over the settings of your Windows and puts back the ones Windows changes.

<p align="center">
  <img src="docs/img/screenshot-home.png" alt="The Quntur window on the Home page: everything in place, the Safe, Balanced and Aggressive profiles and the list of categories" width="100%">
</p>

## What it does

- **197 tweaks in 10 categories:** telemetry, AI and Copilot, ads and suggestions, preinstalled apps, Microsoft Edge, Xbox, hardware, system, other browsers and interface. The full list is in the [catalog](docs/catalog.md).
- **Three profiles:** Safe (34 tweaks), Balanced (87) and Aggressive (109). The other 88 tweaks are in no profile; you switch them on one by one.
- **Only reversible changes, with undo per tweak:** before it changes anything, Quntur saves what was there. Undo restores that, one tweak at a time.
- **Nothing happens until you confirm:** the window lists what will be applied and what will be undone, with the risk of each tweak, before you press **Apply changes**.
- **It keeps watching:** a scheduled task checks at sign-in and a few minutes after each Windows update, and puts back only the settings Windows reset.
- **Tray icon with game mode:** one click switches between removing every Xbox component and keeping the minimum that Halo, Minecraft and other Xbox-account games need.
- **Free RAM, only when you ask:** a button on the Home page and a tray entry give back memory that apps hold on to and show how many MB were freed. It never runs on its own, and it rarely speeds anything up.
- **Before and now:** a Home card measures RAM in use, processes, disk used and boot time the first time you open Quntur and again when you click **Measure now**, so you can see what changed.
- **Keep what you use:** inside a tweak that removes several apps you can untick the ones you want to keep.
- **Windows 11 look:** light and dark themes follow Windows.
- **Seven languages:** English, Spanish, German, French, Italian, Portuguese and Quechua (beta). It starts in your Windows language.

<p align="center">
  <img src="docs/img/screenshot-apps.png" alt="The Preinstalled apps page with the detail pane of the Sponsored apps tweak, showing risk, how to undo and a list of apps to keep or remove" width="49%">
  <img src="docs/img/screenshot-dialog.png" alt="The confirmation dialog listing the changes that will be applied, with a risk label on each" width="49%">
</p>

## How it works

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/how-it-works-dark.svg">
    <img src="docs/img/how-it-works.svg" alt="A loop of three steps around your Windows 11: check reads the current value of every tweak and writes nothing, apply saves the previous value and then makes the change, and guard puts back, at sign-in and after each Windows update, only what Windows reset. Undo restores the saved value from any step." width="100%">
  </picture>
</p>

Quntur has a small engine (`guardian.ps1`) that reads the catalog (`tweaks.psd1`), compares it with your system, and fixes or undoes one tweak at a time. The window never changes Windows itself; it asks the engine to. More in [docs/architecture.md](docs/architecture.md).

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/img/one-tweak-over-time-dark.svg">
    <img src="docs/img/one-tweak-over-time.svg" alt="One tweak over time: apply saves the old value and changes it, a Windows update switches it back, guard puts your choice back, and undo returns the exact old value." width="100%">
  </picture>
</p>

## Download

Get the latest build from the [releases page](https://github.com/InkaNode/quntur/releases/latest). You need Windows 11 and an administrator account. PowerShell 5.1 is already part of Windows.

| | **Quntur-setup.exe** | **Quntur-portable.exe** |
|---|---|---|
| Install | Copies Quntur to `Program Files\Quntur` | Nothing to install; extracts next to the exe |
| Start menu, desktop shortcut | Yes | No |
| Uninstall entry in Windows | Yes | No |
| Scheduled task that re-checks after Windows updates | Yes (you can turn it off) | No |
| Tray icon and game mode | Yes (you can turn it off) | No |
| Updating | Run the new setup: your settings and log are kept | Replace the exe |

Pick **setup** if you want Quntur to keep watching your settings. Pick **portable** to try it, to run it from a USB drive, or if you don't want anything left running.

### Windows says "Windows protected your PC"

The exes are **not code-signed yet**. Windows SmartScreen shows a warning for any download without a known publisher signature, and Quntur is no exception. This is a fact about how the file is distributed, not a verdict on what it does.

What you can do instead of trusting the file blindly:

1. Check that the file is the one published in the release (see the next section).
2. Read the code: everything the exe contains is in this repository, and [docs/building.md](docs/building.md) shows how to build it yourself.
3. If you are satisfied, choose **More info**, then **Run anyway**.

Quntur never turns SmartScreen, Defender or UAC off. When it starts, Windows asks for administrator rights, because it changes machine-wide settings.

### Check the download

Every release includes `SHA256SUMS.txt` with one line per file. In PowerShell, in the folder where you saved the exe:

```powershell
Get-FileHash .\Quntur-setup.exe -Algorithm SHA256
```

The hash must be the one listed for that file name in `SHA256SUMS.txt` from the same release. If it differs, do not run the file.

## What it never touches

Quntur removes ads, telemetry and apps. It does not remove parts of the operating system or its protection:

- **WinSxS**, the component store.
- **Windows Update**: it does not pause, disable or delay updates.
- **Defender, SmartScreen and UAC.**
- **WebView2**, which other apps depend on. You can remove Edge without touching it.
- **XboxService**, and the Microsoft Store itself, which Quntur needs to get removed apps back.

Details, including what the *Medium* and *High* risk labels mean and which tweaks cannot be undone from saved state, are in [docs/safety.md](docs/safety.md).

## How undo works

Before a tweak changes anything, Quntur writes down the real previous state of every registry value, service, scheduled task and app it is about to touch (`estado.json`). Undo puts those values back; for values that did not exist before, it deletes them. You can undo any tweak on its own, or all of them when you uninstall.

Some tweaks remove an app. Those are marked not reversible from saved state: the window tells you before you apply them and how to get the app back, usually from the Microsoft Store. 175 of the 197 tweaks are fully reversible and 22 are not; the [catalog](docs/catalog.md) marks which.

## Updating

Quntur's window can check the releases of `InkaNode/quntur` on GitHub, or a local file or folder if you keep your builds elsewhere. It downloads the exe and `SHA256SUMS.txt` of the same release, checks the SHA256, and only then offers the update. It never installs anything without your click. The background task never uses the network. Details in [docs/updating.md](docs/updating.md).

## Compared with other tools

These are good projects that solve a neighbouring problem. The facts below come from their own repositories and sites (checked in December 2026); the research notes are in [`dev/gap-report.md`](dev/gap-report.md) and [`dev/tinyos-notes.md`](dev/tinyos-notes.md).

| | What you run | License | Source available |
|---|---|---|---|
| **Quntur** | An app on an installed Windows 11 | AGPL-3.0 | Yes |
| [AtlasOS](https://github.com/Atlas-OS/Atlas) | A modification of Windows, described as "open and lightweight" | GPL-3.0 | Yes |
| [tiny11builder](https://github.com/ntdevlabs/tiny11builder) | A tool that builds a smaller Windows 11 image | None declared on GitHub | Yes |
| [Win11Debloat](https://github.com/Raphire/Win11Debloat) | A PowerShell script (Windows 10 and 11) | MIT | Yes |
| [tinyOS](https://tinyos.veloticstudios.com/) | A custom ISO built from your Windows 11 ISO | Closed, paid | No; it publishes no list of what it removes |

What sets Quntur apart is the combination, not any single feature:

- It works on the Windows you already have; there is no ISO to build or reinstall.
- Every tweak saves its previous state and has its own undo.
- It checks again after each Windows update and puts back what Windows reset.
- It has a graphical window that explains each tweak, its risk and how to undo it.

If you want a trimmed image before installing Windows, an ISO builder is the right tool. If you want to tweak an installed system once, a script is lighter. Quntur is for keeping an installed system the way you set it.

Quntur is not affiliated with any of them. Some of its tweaks were identified by studying what these projects publish; the `Source` field of a tweak in `tweaks.psd1` records it when the idea did not start in Quntur.

## FAQ

**Is it safe?**
It only makes changes it can describe and, apart from the 22 app removals, undo. It never touches the things listed in [What it never touches](#what-it-never-touches). Start with the Safe profile and read the confirmation dialog. [docs/safety.md](docs/safety.md) has the details.

**Does it work on Windows 10?**
Quntur is built and tested for Windows 11. It is not supported on other versions.

**Does it send data anywhere?**
The engine and the background task never use the network. The window uses it in two cases: when it checks for or downloads an update, and when you open the InkaNode website from it. Reinstalling a Microsoft Store app uses `winget`.

**Does it break Windows Update?**
No. It does not touch Windows Update. It does turn off the diagnostic tasks that collect usage data, and it leaves alone the ones Windows uses to decide which updates are safe for your PC.

**Will Windows undo my settings after an update?**
Sometimes, yes. That is what the scheduled task is for: a few minutes after each update it checks and puts back only what changed.

**Can I use it for gaming?**
Yes. The Xbox category has a "Minimum for games" mode that keeps sign-in, licenses, cloud saves and multiplayer, and a tray switch for it.

**How do I uninstall it?**
Setup edition: use **Installed apps** in Windows Settings or the uninstall entry; the uninstaller can undo all tweaks first. Portable edition: undo what you want in the window, then delete the folder.

**Where does Quntur keep its data?**
Next to its scripts, in the install folder or the portable folder: `config.json`, `estado.json`, `revision.json`, `registro.jsonl`, `progreso.json` and `guardian.log`. See [docs/architecture.md](docs/architecture.md).

**Why PowerShell 5.1?**
It ships with Windows 11, so there is nothing else to install. The window is WPF, and the launcher is a small C# program that Windows can compile without extra tools.

**An antivirus flags the exe. What now?**
The exes are unsigned and wrap PowerShell scripts, which some products treat with suspicion. Compare the SHA256 with `SHA256SUMS.txt`, read the source, or build it yourself.

## Building from source

You need Windows 11 and nothing else: the build uses the .NET Framework compiler that ships with Windows.

```powershell
powershell -ExecutionPolicy Bypass -File dev\build-exe.ps1
```

This writes `dist\Quntur-setup.exe` and `dist\Quntur-portable.exe`. To run from source, start `guardian.ps1 -UI` in PowerShell. Checks, tests and the release steps are in [docs/building.md](docs/building.md).

## Translating

Every visible text is in `lang\<code>.psd1`. Spanish is the reference file; the other six follow it key by key. To fix a translation, edit that file. To add a language, see [docs/translating.md](docs/translating.md).

## Docs

- [Architecture](docs/architecture.md): engine, catalog, window, launcher, installer, tasks and state files
- [Catalog](docs/catalog.md): every tweak, generated from the source
- [Safety](docs/safety.md): what it never touches, risk levels and undo
- [Updating](docs/updating.md)
- [Building](docs/building.md)
- [Translating](docs/translating.md)
- [Changelog](CHANGELOG.md)

## License

Quntur is free software under the [GNU Affero General Public License v3.0](LICENSE). If you run a modified version as a network service, the AGPL asks you to offer its source to the users of that service.

---

<p align="center"><a href="https://inkanode.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/inkanode/.github/main/brand/powered-by-dark.svg"><img src="https://raw.githubusercontent.com/inkanode/.github/main/brand/powered-by-light.svg" width="184" height="40" alt="Powered by InkaNode"></picture></a></p>
