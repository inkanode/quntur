# Architecture

Quntur is a handful of PowerShell scripts, XAML files and data files, wrapped by one small C# launcher. There is no service, no driver and no runtime to install: everything runs on the Windows PowerShell 5.1 that ships with Windows 11.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="img/architecture-dark.svg">
    <img src="img/architecture.svg" alt="The window, the tray icon and the scheduled task all call one engine. The engine reads the catalog, saves the value each tweak replaces, and reads and changes the registry, services, scheduled tasks, Store apps, policies and features. WinSxS, Windows Update, Defender, SmartScreen, UAC, WebView2 and XboxService are never touched." width="100%">
  </picture>
</p>

## Layout

| Path | What it is |
|---|---|
| `guardian.ps1` | The engine. Checks, fixes and undoes tweaks; installs the scheduled task. |
| `tweaks.psd1` | The catalog: 197 tweaks as plain data. |
| `lang/*.psd1` | All visible text, one file per language. |
| `ui/ui.ps1`, `ui/ui.xaml`, `ui/theme.xaml`, `ui/common.ps1` | The main window (WPF) and what it shares with the installer window. |
| `ui/setup.ps1`, `ui/setup.xaml` | The installer and uninstaller window. |
| `ui/update.ps1` | The updater logic. See [Updating](updating.md). |
| `launcher/Quntur.cs` | The C# source of both exes. |
| `brand/` | The logo (SVG, PNG sizes, `.ico`) and the script that generates it. |
| `dev/` | Build script, checks, tests and research notes. Not shipped. |

## Engine

`guardian.ps1` is the only code that changes Windows. It reads the catalog and `config.json` (which tweaks are on), and for each enabled tweak it runs a handler per action type. It always works one tweak at a time and records what it did.

Modes:

| Flag | What it does |
|---|---|
| `-Check` | Reports what is out of place. Changes nothing (except adopting, see below). |
| *(none)* | Fixes what is out of place and logs it. |
| `-Install` | Fixes, then registers the scheduled task. |
| `-TaskOnly` | Registers the scheduled task and nothing else (the installer uses it). |
| `-Deshacer id1,id2` | Undoes those tweaks and removes them from `config.json`. |
| `-Solo id1,id2` | Limits a check or fix to those tweaks. |
| `-Juegos` / `-SinJuegos` | Game mode: keep the minimum Xbox components, or remove all of them. |
| `-Conservar n1,n2` / `-NoConservar n1,n2` | Keep, or stop keeping, individual apps inside a tweak that removes several. |
| `-Adopt` | Record in `config.json` the tweaks that are already in place. |
| `-UI [-Tray]` | Open the window (`ui\ui.ps1`), optionally in the tray. |

(The flag names for game mode, undo and keep are Spanish because they predate the English release. They are stable.)

Every run, including `-Check`, adopts the catalog tweaks that are already in place and not yet in `config.json`. Adopting is the only thing `-Check` writes. It never adopts a tweak you turned off on purpose, tweaks in a group, or custom ones.

**Handlers.** A tweak is a list of actions. The action types and the order they run in:

1. `Reg`: a registry value (DWORD or string), or a key's default value.
2. `Service`: a service start type.
3. `Task`: a scheduled task, enabled or disabled.
4. `Appx`: an app package, absent or present, with its Microsoft Store id so it can be reinstalled.
5. Custom handlers for what the first four cannot express: integrated GPU, Edge removal, OneDrive removal, hibernation, duplicate removable drives in File Explorer and Compact OS.

**Groups.** Tweaks of one group exclude each other. Today there is one group, `xbox`, with the two tweaks `xbox.minimo` and `xbox.quitado`.

**Before it changes, it saves.** For each action without a saved record, the engine reads the real current state and writes it to `estado.json`, then acts. Undo reads that record and restores it, or deletes what did not exist before. A registry key that Quntur created is removed again only if it is still empty. If there is no saved state, undo falls back to the `Default` in the catalog.

## Catalog

`tweaks.psd1` is data only: no scriptblocks and no variables. Each tweak has an `Id`, a `Category`, a `Risk` (`Bajo`, `Medio`, `Alto`), the `Profiles` it belongs to (`Seguro`, `Equilibrado`, `Agresivo`, or none), a `Reversible` flag, how much restart it needs and its `Actions`. The names and descriptions are not in the catalog: they live in `lang/<code>.psd1` under `tw.<id>.name` and `tw.<id>.desc`.

The ids, profile names and risk values are Spanish identifiers. The interface shows them translated (Safe, Balanced, Aggressive; Low, Medium, High). The list in English is in [catalog.md](catalog.md), generated from these two files by `dev/gen-docs.ps1`.

The catalog is too large for `Import-PowerShellDataFile` on PowerShell 5.1 (it hits the node limit). The engine, the window and the dev scripts load it as a scriptblock checked with `CheckRestrictedLanguage`, which accepts literals only, so a catalog file can never run code.

## Interface

The main window is WPF built from XAML (`ui.xaml`, `theme.xaml`) and driven by `ui.ps1`. It follows the Windows light or dark setting and the Windows 11 look.

- It is **elevated**: if started without administrator rights, it relaunches itself through UAC. Only one instance runs at a time.
- It **never changes the system itself**. It asks the engine to, as a child process, and follows its progress through `progreso.json`.
- It shows state from `config.json`, `revision.json` and `registro.jsonl`, in the language you chose.
- Changes are staged: you toggle tweaks, a bar shows how many are pending, and the confirmation dialog lists what will be applied and what will be undone before anything runs.
- The tray icon, when on, shows how many tweaks are out of place and has a **Game mode** entry and a **Free RAM** entry (manual only, it never runs on its own).

`ui/common.ps1` holds what the main window and the installer share: design tokens, the language loader, window helpers and the code that creates and removes tasks and shortcuts. For previews, `ui.ps1 -Shot <png>` renders the window offscreen to PNG files without starting the engine or writing any state; the screenshots in the README come from it.

## Launcher and editions

`launcher/Quntur.cs` is compiled with the `csc.exe` that ships with .NET Framework 4 into two exes. The app files are embedded in each as a zip, next to a small `edition.txt` file generated at build time.

- **`Quntur-portable.exe`** (`edition.txt` = `portable`): extracts into a `Quntur` folder next to the exe (or `%LOCALAPPDATA%\Quntur` if that is not writable) and starts `guardian.ps1 -UI`. The engine refuses `-Install` and `-TaskOnly` in this edition, and the window cannot create the startup task, the tray task or the Start menu shortcut.
- **`Quntur-setup.exe`** (`edition.txt` = `installed`): extracts to a temporary folder and opens the installer window (`ui/setup.ps1`). After installing, `Quntur.exe` in the install folder starts the app directly, and `Quntur.exe /uninstall` runs the uninstaller from a temporary copy so the install folder is not locked.
- Running from a source checkout has no `edition.txt`: all features are available.

User data (`config.json`, `estado.json`, `revision.json`, `registro.jsonl`, `metrics.json`, `guardian.log`, `juegos.on`, `progreso.json`) is never overwritten or extracted from the zip, so updating keeps it.

## Installer

`ui/setup.ps1` is one window for install, update and uninstall. Installing copies the app to `%ProgramFiles%\Quntur`, then does the optional steps you chose: the monitoring task, the tray task, the Start menu and desktop shortcuts, and the `Quntur` entry under `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall` (publisher InkaNode) so it shows in Installed apps. Installing over an existing copy updates the files and keeps your settings and log. Uninstalling can first undo every tweak (you can clear that option), then removes the tasks, shortcuts, files and the uninstall entry.

## Scheduled tasks

Both are created by the setup edition and can be turned off in Settings. The portable edition never creates them.

| Task | When | What |
|---|---|---|
| `Quntur` | At sign-in (after 2 minutes) and after Windows Update installs an update (event 19 of `Microsoft-Windows-WindowsUpdateClient`, after 5 minutes) | Runs `guardian.ps1` hidden as you, with highest privileges. It fixes only what was reset. 30-minute limit; runs on battery. |
| `Quntur bandeja` | At sign-in | Starts the window in the tray (`guardian.ps1 -UI -Tray`). |

## State files

All of them are written next to `guardian.ps1`. Writes are atomic (a temporary file, then a rename), so a crash never leaves half a file.

| File | Written by | Contents |
|---|---|---|
| `config.json` | Engine and window | `version` (2), `profile` (`null` when you picked tweaks by hand), `enabled` (ids that are on), `off` (ids you turned off on purpose, never adopted again), `keep` (apps you keep inside a multi-app tweak), `lang` (`auto` or a language code), `tray` and the `update` settings. |
| `estado.json` | Engine | The previous state, for undo: `{ "<tweak id>": { "<action key>": <state> } }`. The action key is `Reg\|<path>\|<name>`, `Service\|<name>`, `Task\|<path><name>`, `Appx\|<name>` or `Custom\|<handler>`. |
| `revision.json` | Engine | Date, mode and, per tweak, the notes from the last check or fix. Each note is data (`k` and `a`: a message key and its arguments), and the text is built in the current language when shown. |
| `registro.jsonl` | Engine | The journal: one JSON line per check, fix or undo. The window shows it in your language. |
| `progreso.json` | Engine | Live progress for the window: `pid`, `mode` (`fix`, `check` or `undo`), `i` (tweaks done), `n` (tweaks in this pass) and `id`. Deleted when the pass ends. |
| `metrics.json` | Window | The "Before and now" card: `first` (taken once, by itself, the first time the window opens) and `last` (taken when you click **Measure now**), each with `RamMB`, `Procs`, `DiskGB`, `BootS` (seconds, or `null`) and `Date`. The window never overwrites `first`. |
| `guardian.log` | Engine | The same runs as text. Past 512 KB only the last 300 lines are kept. |
| `juegos.on` | Engine | An empty flag file: game mode is on (the minimum Xbox components are kept). |

These files are in `.gitignore`. `config.json` and `estado.json` are what make undo possible: if you delete `estado.json`, Quntur no longer knows what your system looked like before.

## Development hooks

`dev/check-catalog.ps1` parses the scripts, checks that the catalog and all seven language files have the same keys and that every tweak has an icon, and renders the window offscreen. `dev/check-brand.ps1` runs it and then checks the brand rules. `dev/gen-docs.ps1` regenerates [catalog.md](catalog.md). See [Building](building.md).
