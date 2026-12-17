# Translating

Quntur ships in seven languages: English (`en`), Spanish (`es`), German (`de`), French (`fr`), Italian (`it`), Portuguese (`pt`) and Quechua (`qu`, shown as *Runasimi (beta)*). Every word the interface shows comes from one file per language in `lang\`, so improving a translation never needs code.

By default Quntur uses your Windows display language and falls back to English when it does not have it. You can pick another in Settings. Any key missing from a language file falls back to Spanish, which is the reference.

## Fix or improve a translation

1. Open `lang\<code>.psd1` in an editor that keeps UTF-8 **with BOM** (Visual Studio Code: *Save with Encoding*, then *UTF-8 with BOM*).
2. Change the text on the right of the `=`. Do not change the key on the left.
3. Run the check:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File dev\check-brand.ps1
   ```

4. Start the window (`guardian.ps1 -UI`), choose your language in Settings and look at the text in place. Long text can wrap or be cut, so check the places where yours is longer than the English.

## The file format

A language file is a PowerShell data file, a single hashtable of `'key' = 'text'` lines:

```powershell
@{
  'nav.home' = 'Home'
  'cat.privacidad.name' = 'Privacy and telemetry'
  'tw.telemetria.servicios.name' = 'Telemetry services'
  'tw.telemetria.servicios.desc' = 'Turns off the services that collect and send usage data.'
}
```

Rules:

- **Literals only.** The file is loaded in PowerShell's restricted language: no variables, no expressions, no `$(...)`. A `$` inside a single-quoted string is fine.
- **Single quotes.** To write an apostrophe inside a text, double it: `'doesn''t'`.
- **Placeholders** such as `{n}`, `{dir}` or `{name}` are replaced at run time. Keep them exactly, in any position that suits your language.
- **Plurals:** when a text uses `{n}`, you can give two forms separated by `|`: the singular, then the plural (`'{n} change|{n} changes'`). French and Portuguese use the singular for 0 and 1; the other languages for exactly 1.
- Keys use the Spanish identifiers of the catalog (`privacidad`, `telemetria.servicios`). Do not translate them.
- Do not add or remove keys in one language only. `dev\check-catalog.ps1` fails if any language has a key the others do not.

### Key families

| Prefix | What it is |
|---|---|
| `app.*`, `win.*`, `nav.*`, `home.*`, `search.*`, `opt.*` | The window: title bar, navigation, Home, search, Settings. |
| `cat.<id>.name` and `.desc` | A category. |
| `tw.<id>.name` and `.desc` | A tweak: its name and its description. 190 of each. |
| `risk.*`, `rev.*`, `det.*`, `dlg.*` | Risk labels, how-to-undo notes, the detail pane and the confirmation dialog. |
| `note.*` | The notes in the log (what a check or fix found or did). |
| `tray.*` | The tray icon menu and tooltip. |
| `setup.*` | The installer and uninstaller window. |

The English file `lang\en.psd1` is the easiest to read when you start a new language. Spanish `lang\es.psd1` is the one the checks compare against.

## Add a new language

1. Copy `lang\en.psd1` to `lang\<code>.psd1`, where `<code>` is the two-letter ISO 639-1 code (`nl`, `ja`, ...), and translate every value. Save it as UTF-8 with BOM.
2. Register the code. The list of languages is written in a few places, because the engine, the window and the checks each load the files:
   - `$LangCodes` in `guardian.ps1` and in `ui\common.ps1`, and the display name in `$LangName` in `ui\common.ps1` (the language's own name, for example `nl = 'Nederlands'`);
   - the list of codes in `dev\check-catalog.ps1`.
3. Run `dev\check-brand.ps1`. It tells you which keys are missing or extra, and whether the BOM is there.
4. Open a pull request. If you are not sure about some strings, say so: marking a language as beta (as Quechua is) is better than shipping text nobody has read.

`ui\*.ps1` and `guardian.ps1` are ASCII only on purpose: a translation never goes into the code, only into `lang\`.

## Tweak names and the catalog

Names and descriptions of tweaks are translated, but ids, profile names (`Seguro`, `Equilibrado`, `Agresivo`) and risk values (`Bajo`, `Medio`, `Alto`) are identifiers and stay as they are. [catalog.md](catalog.md) is generated from `lang\en.psd1`, so if you change an English name, run `dev\gen-docs.ps1`.
