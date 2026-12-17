# tinyOS (Velotic Studios) as a benchmark

Source: https://tinyos.veloticstudios.com/ (+ /faq, /tiny1127h2v7), read 2026-12-17.
Closed and paid: it builds a custom ISO from a user-supplied Windows 11 ISO. It publishes no source, no changelog and no list of what it removes, so it cannot be compared item by item. Compare on outcomes instead.

Vendor claims (not verified): idle RAM 3 GB -> 600-800 MB; background processes ~200 -> ~80; disk ~40 GB -> 3-5 GB; boot >2 min -> ~15 s; sponsored apps 35 -> 0.
Defaults it keeps: Windows Update on (feature updates paused), Defender (user chooses at first boot), Search, Explorer, Store, gaming components.

Ideas for Quntur that are reversible and outside the forbidden list (WinSxS, Windows Update, Defender, WebView2, XboxService):
- Clean layout: no Start menu pins, taskbar with only Search/Explorer/Store, desktop with only Edge and Recycle Bin (interfaz, no profile).
- Fewer processes: HKLM\SYSTEM\CurrentControlSet\Control\SvcHostSplitThresholdInKB set to installed RAM in KB (restore 0x380000) groups svchost services; non-essential services to Manual instead of Disabled (winutil style). Verify against the gap report.
- Disk: `compact /compactos:always` (undo: `compact /compactos:never`) as a Custom handler; hibernation is already covered.
- Measure: add an idle RAM / process count / disk-used readout before and after so Quntur can show its result against these numbers.
Not copyable: ISO-level component removal (not reversible) and pausing feature updates (Windows Update is off-limits).

# Velotic (same company) as a benchmark

Source: https://veloticstudios.com/ (+ /download, /bundle, /enterprise), read 2026-12-17. Paid ($29 Basic, $120/yr Pro), closed, installer only, no source or script. About 150 switches, published as display labels only (no package, service or registry names).

Candidates for Quntur (check against tweaks.psd1 and dev/gap-report.md first; only reversible, outside the forbidden list):
- Apps: Clipchamp, To Do, Outlook / Mail & Calendar, Photos, Calculator, Clock, Paint, Notepad, Terminal, Weather, News, People, Tips, Media Player, Movies & TV, Quick Assist, Dev Home (Store apps: reversible only with a msstore ID). Never the Store itself.
- Media codecs: HEVC, HEIF, AV1, VP9, MPEG-2, WebP, raw image extensions (Store packages; Medio risk: some apps stop opening those files).
- Optional capabilities/features: OpenSSH Client, PowerShell ISE, VBScript, IE mode, Hello Face, Steps Recorder, Print Management, WordPad (reversible with Add-WindowsCapability / Enable-WindowsOptionalFeature, which needs internet).
- Settings: clipboard history, search indexing (WSearch), background apps, startup apps, reserved storage (DISM /Set-ReservedStorageState, reversible), Store app auto-update, tailored experiences, Timeline, visual effects, power plans, drive compression (CompactOS).
- Cleanup (temp, prefetch, Start recommendations): not reversible, so a separate "Limpieza" tool, not catalog tweaks.
Excluded: Defender, Tamper Protection, UAC, SmartScreen, Windows Update / pause until 2100, System Protection and restore points, paging file (all security or stability risks, or off-limits).
