# Safety

Quntur changes settings on a system you depend on, so this page says exactly what it will and will not do. If something here does not match what the app does, that is a bug: please open an issue.

## What it never touches

These are excluded by design, and no tweak in the [catalog](catalog.md) targets them:

| Left alone | Why |
|---|---|
| **WinSxS** (the component store) | Deleting from it can leave Windows unable to repair itself or to update. |
| **Windows Update** | Quntur does not pause, disable or delay updates, and it does not disable the update services. The diagnostic tasks it turns off are not the ones Windows uses to decide which updates are safe for your PC. |
| **Defender, SmartScreen and UAC** | They are your protection. Quntur works with them on. |
| **WebView2** | Many apps depend on it. You can remove Edge without it: the uninstaller leaves WebView2 alone. |
| **XboxService** | Games that sign in with an Xbox account need it. The Xbox tweaks work around it. |
| **The Microsoft Store itself** | It is how removed apps come back. |

Quntur also never deletes your files. Removing OneDrive leaves your local OneDrive files where they are.

## Permissions

Quntur asks for administrator rights through the normal Windows UAC prompt, because it changes machine-wide settings (HKLM, services, scheduled tasks and apps for all users). The window starts the engine; the engine is the only part that changes anything. The scheduled task runs as you, hidden, and only checks and fixes what is in your `config.json`.

The engine and the background task never use the network. The window does so only to check for an update (see [Updating](updating.md)), to open a link when you click it, and, through `winget`, to reinstall a Microsoft Store app when you ask to bring it back.

## Risk levels

Every tweak has a risk label, shown in the window next to it and in the confirmation dialog.

| Level | Meaning in the window |
|---|---|
| **Low** | Only changes settings; easily undone. |
| **Medium** | Removes something you may use; it can be recovered. |
| **High** | Hard to undo or may break something you use. |

Of the 197 tweaks, 143 are Low, 52 are Medium and 2 are High. The two High ones are `edge.quitar` (uninstalls Microsoft Edge) and `sistema.cierre-rapido` (Windows closes hung apps, and apps still open at shutdown, without waiting, so unsaved work can be lost). The [catalog](catalog.md) lists the risk of each.

The profiles are a starting point, not a promise:

- **Safe** (34 tweaks) is meant to be changes almost anyone can live with.
- **Balanced** (87) adds more telemetry and ad tweaks and removes apps most people do not use.
- **Aggressive** (109) adds the bigger removals, such as Edge.
- 88 tweaks are in no profile because they are a matter of taste or have side effects. You switch them on one at a time.

Read the confirmation dialog before you press **Apply changes**. It lists what will be applied and what will be undone, with the risk of each, and warns about the ones that cannot be undone from saved state.

## How undo works

1. **Before** Quntur changes an action, it reads the real current state (the registry value or that it did not exist, the service start type, whether the task was enabled, whether the app was installed) and writes it to `estado.json`.
2. **Undo** reads that record and puts the state back. A value that did not exist is deleted; a registry key Quntur created is removed again if nothing else was put in it.
3. If there is no record, undo falls back to the default written in the catalog.
4. The window shows what will be undone before it does it, and every run is logged in `guardian.log` and `registro.jsonl`.

You can undo one tweak, several, or all of them when you uninstall. Undo needs `estado.json`: do not delete it while you still want to be able to go back.

### Tweaks that cannot be undone from saved state

22 of the 197 tweaks remove an app or a component. Quntur cannot restore a removed app from a saved registry value, so it marks them **not reversible** in the window and in the [catalog](catalog.md), and warns you before you apply them. The warning says how to get it back:

- Most apps: reinstall from the Microsoft Store. Quntur knows the Store id of the apps in these tweaks and can reinstall them when you undo, but this needs an internet connection and the Store.
- Copilot, Widgets and Web search in Start: the policy undoes itself; the app comes back from the Store.
- Teams: from microsoft.com/teams.
- Edge: from microsoft.com/edge. Outside the EU, Windows may refuse the uninstaller.

Some other tweaks are reversible but have a cost worth knowing about:

- **Hibernation off** deletes `hiberfil.sys` (several GB) and also turns off fast startup. Undo turns hibernation back on only if it was on before.
- **Compact OS** compresses system files; applying it takes minutes.
- **Integrated graphics off** only runs when a dedicated GPU has at least twice the video memory and no monitor is on the integrated one.

## If something goes wrong

- Undo the tweak from its detail pane, or all of them from the uninstaller.
- Read `guardian.log` (or open the Log panel in the window): it lists what each run did.
- Windows System Restore is not touched by Quntur. If you want a restore point before a large change, create one first.
- Report the problem in the [issue tracker](https://github.com/InkaNode/quntur/issues) with the tweak id and the relevant lines of `guardian.log`. Remove anything personal from the log first.
