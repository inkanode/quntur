# Building from source

You need Windows 11. The build uses the .NET Framework compiler (`csc.exe`) that ships with Windows, so there is nothing to install. Python is only needed to regenerate the logo and the pictures in `docs\img`.

## Run from source

Open PowerShell and, from the repository root:

```powershell
powershell -ExecutionPolicy Bypass -File .\guardian.ps1 -UI
```

The window asks for administrator rights through UAC and starts. A source checkout has no `edition.txt`, so every feature is available, including the scheduled task. The state files (`config.json`, `estado.json` and the rest) are written next to `guardian.ps1`; they are in `.gitignore`.

Running the engine from the command line without `-UI` **changes your system** (use `-Check` to only report). The flags are in [Architecture](architecture.md#engine).

## Build the exes

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File dev\build-exe.ps1
```

This writes to `dist\` (ignored by git):

| File | Contents |
|---|---|
| `Quntur-setup.exe` | The launcher with the app embedded and `edition.txt` = `installed`. |
| `Quntur-portable.exe` | The same, with `edition.txt` = `portable`. |
| `SHA256SUMS.txt` | The SHA256 of both exes, in `sha256sum` format. |

The version comes from the `VERSION` file at the repository root. It is compiled into the exes and shipped inside them as `VERSION`.

What goes into the zip is a whitelist in `dev\build-exe.ps1`: `guardian.ps1`, `tweaks.psd1`, everything under `ui\` and `lang\`, `VERSION`, `brand\quntur.ico` and the `brand\quntur-*.png` icons. Never packed: `dev`, `dist`, `launcher`, `docs`, user data, logs and screenshots. A file you add that the app needs at run time has to be added to that list.

## Checks

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File dev\check-brand.ps1
```

This runs `dev\check-catalog.ps1`, then the brand rules. Together they check that:

- `guardian.ps1` and `ui\ui.ps1` parse, and contain only ASCII (visible text lives in `lang\`).
- Tweak ids in the catalog are unique, and every id has an icon in `ui.ps1`.
- The seven language files have a BOM, exactly the same keys as `es.psd1`, and a name and description for every tweak.
- The window renders offscreen to a PNG (`ui.ps1 -Shot`).
- The old product spelling is nowhere outside lines marked `# legacy`.
- The brand files exist.

Then regenerate the catalog page whenever `tweaks.psd1` or `lang\en.psd1` change:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File dev\gen-docs.ps1
```

It rewrites `docs\catalog.md` from the two files and does nothing else. Commit the result with the change that caused it.

### Tests

`dev\test-*.ps1` are developer tests. Read each header before you run one, because some of them touch the machine:

| Script | What it does |
|---|---|
| `test-reg.ps1` | Tests the engine's registry handler against a throwaway key under `HKCU:\Software`. |
| `test-keep.ps1` | Tests the per-app "keep" logic with a temporary `config.json`. Does not touch the system. |
| `test-exe.ps1` | Extracts `Quntur-portable.exe` into a temporary folder and drives the window with UI Automation. Never clicks Apply. |
| `test-setup.ps1` | Runs the **real** installer, then the uninstaller, with UI Automation. It writes to `Program Files`, the registry and the scheduled tasks, and needs an elevated PowerShell on an interactive desktop. Run it on a test machine. |

## Adding or changing tweaks

1. Edit `tweaks.psd1`. Keep it data only: no variables or scriptblocks. Give the tweak an id, a category, a risk, its profiles and its actions, and set `Reversible = $false` only when it removes an app.
2. Add `tw.<id>.name` and `tw.<id>.desc` to every file in `lang\` (the checks fail if one is missing), and an icon for the id in `ui\ui.ps1`.
3. Run the checks, then `dev\gen-docs.ps1`.

`dev\gen-batch.ps1` appends a batch of tweaks, their texts and their icons in one go; the `dev\batch*-defs.ps1` files are the definitions that were added that way, and `dev\gap-report.md` is the comparison of the catalog with seven other tools that guided them. `dev\catalog-spec.md` is the curated spec for the expansion.

## Brand and graphics

- `brand\build_logo.py` generates `quntur.svg` (for light backgrounds), `quntur-dark.svg`, `quntur-mono.svg`, `quntur-reverse.svg`, the app tile `quntur-tile.svg`, the construction sheet `quntur-construction.svg`, `samples.html` and the `LogoLight` and `LogoDark` images in `ui\theme.xaml`, from a few parameters, and asserts the geometry (ring cuts parallel to the feathers, the gap, spacing at 16 px, centering). Run it with `python brand\build_logo.py`. `python brand\build_logo.py --png <path to chrome.exe>` also renders `quntur-<size>.png` and `quntur.ico` from the app tile (needs Pillow).
- `brand\build_docs.py` draws the pictures in `docs\img\` (banner, social preview and the three diagrams, each light and dark) with the logo that `build_logo.py` made. `social-preview.png` (1280 by 640, for the repository's social card in GitHub settings) is rendered from `social-preview.svg` with headless Chrome or Edge (use the full path to `msedge.exe` or `chrome.exe` if it is not on your `PATH`):

```powershell
msedge --headless=new --screenshot=social-preview.png --window-size=1280,640 social-preview.svg
```

- The screenshots in the README come from `powershell -STA -File ui\ui.ps1 -Shot <png>`, which renders the window offscreen, starts no engine and writes no state. It writes several PNGs next to the one you name; use a temporary folder.

## Releasing

Releases are built by GitHub Actions, never by hand.

1. The first commit of a new version is `chore: bump version to X.Y.Z`, which changes `VERSION`; add its section to `CHANGELOG.md`. The paragraph under the version heading is the release summary, so write it for users.
2. Push to `main`. [CI](../.github/workflows/ci.yml) runs the checks and tests, confirms `docs/catalog.md` is regenerated, and builds both exes.
3. When CI passes, [Release](../.github/workflows/release.yml) builds again, writes the notes with `dev\release-notes.ps1` (the version's `CHANGELOG.md` section, then the downloads with their SHA256) and publishes the release `vX.Y.Z` with `Quntur-setup.exe`, `Quntur-portable.exe` and `SHA256SUMS.txt`. The [updater](updating.md) looks for exactly those names.
4. Later pushes with the same `VERSION` republish that release, so it always holds every commit since the bump.

## Conventions

- `.ps1` files that ship in `ui\` and `guardian.ps1` are ASCII only. Anything a person reads goes in `lang\`.
- Language files are UTF-8 **with** a BOM.
- Files are not line-ending normalised (`.gitattributes` sets `-text`). Keep the endings a file already has.
- The product name is written `Quntur`; the check rejects the old spelling outside `# legacy` lines.
