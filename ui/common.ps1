# Quntur: helpers shared by ui.ps1 and setup.ps1 (dot-sourced). Native types, design tokens, language loader, XAML loader,
# window helpers and the scheduled-task / shortcut scriptblocks. ASCII only. The caller sets $Root (app root) first.
if (-not $Root) { $Root = Split-Path -Parent $PSScriptRoot }
$PsExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$StartLnk = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Quntur.lnk'
$DesktopLnk = Join-Path ([Environment]::GetFolderPath('CommonDesktopDirectory')) 'Quntur.lnk'
$Ico = Join-Path $Root 'brand\quntur.ico'
$OldLnk = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Kuntur.lnk' # legacy

# ---------- Native helpers: bindable data, Mica, live theme, shortcut AppUserModelID ----------
if (-not ('Quntur.Bag' -as [type])) {
  Add-Type -ReferencedAssemblies WindowsBase -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Runtime.InteropServices;
using System.Windows.Threading;
using Microsoft.Win32;
namespace Quntur {
  // Bindable dictionary: {Binding [key]}. Begin/End group the change notifications.
  public class Bag : INotifyPropertyChanged {
    readonly Dictionary<string, object> d = new Dictionary<string, object>();
    int hold; bool dirty;
    public event PropertyChangedEventHandler PropertyChanged;
    public object this[string k] {
      get { object v; return d.TryGetValue(k, out v) ? v : null; }
      set { d[k] = value; Fire(); }
    }
    void Fire() {
      if (hold > 0) { dirty = true; return; }
      PropertyChangedEventHandler h = PropertyChanged;
      if (h != null) h(this, new PropertyChangedEventArgs("Item[]"));
    }
    public void Begin() { hold++; }
    public void End() { if (hold > 0) hold--; if (hold == 0 && dirty) { dirty = false; Fire(); } }
  }
  public static class Native {
    [StructLayout(LayoutKind.Sequential)] struct MARGINS { public int l, r, t, b; }
    [DllImport("dwmapi.dll")] static extern int DwmSetWindowAttribute(IntPtr h, int a, ref int v, int s);
    [DllImport("dwmapi.dll")] static extern int DwmExtendFrameIntoClientArea(IntPtr h, ref MARGINS m);
    [DllImport("kernel32.dll")] static extern IntPtr GetConsoleWindow();
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr h, int c);
    [DllImport("user32.dll")] static extern IntPtr SendMessage(IntPtr h, int msg, IntPtr w, IntPtr l);
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int SetCurrentProcessExplicitAppUserModelID(string id);
    [DllImport("shell32.dll", CharSet = CharSet.Unicode)] static extern int GetCurrentProcessExplicitAppUserModelID(out IntPtr id);
    // The process is powershell.exe: without its own AppUserModelID the taskbar button is grouped as PowerShell.
    // It must run before any window is created.
    public static int SetProcessAppId(string id) { return SetCurrentProcessExplicitAppUserModelID(id); }
    public static string GetProcessAppId() {
      IntPtr p; if (GetCurrentProcessExplicitAppUserModelID(out p) != 0 || p == IntPtr.Zero) return "";
      string s = Marshal.PtrToStringUni(p); Marshal.FreeCoTaskMem(p); return s;
    }
    // WM_SETICON (0x80): which 1 = big (Alt+Tab, taskbar), 0 = small (border and title).
    public static void SetIcon(IntPtr h, int which, IntPtr hIcon) { SendMessage(h, 0x80, (IntPtr)which, hIcon); }
    public static IntPtr GetIcon(IntPtr h, int which) { return SendMessage(h, 0x7F, (IntPtr)which, IntPtr.Zero); }
    // Hides the powershell.exe console that hosts the window (if any).
    public static void HideConsole() { IntPtr h = GetConsoleWindow(); if (h != IntPtr.Zero) ShowWindow(h, 0); }
    public static void Dark(IntPtr h, bool dark) { int v = dark ? 1 : 0; DwmSetWindowAttribute(h, 20, ref v, 4); }
    // Mica (attribute 38 = 2) and extended frame; false if the system does not support it.
    public static bool Mica(IntPtr h, bool dark) {
      Dark(h, dark);
      int m = 2; int r = DwmSetWindowAttribute(h, 38, ref m, 4);
      MARGINS mg = new MARGINS(); mg.l = -1; mg.r = -1; mg.t = -1; mg.b = -1;
      int r2 = DwmExtendFrameIntoClientArea(h, ref mg);
      return r == 0 && r2 == 0;
    }
  }
  // Notifies on the interface thread when the user preferences change (light/dark theme).
  public class ThemeWatch {
    public event Action Changed;
    readonly Dispatcher disp; readonly UserPreferenceChangedEventHandler hnd;
    public ThemeWatch(Dispatcher d) {
      disp = d;
      hnd = delegate(object s, UserPreferenceChangedEventArgs e) {
        disp.BeginInvoke(new Action(delegate { Action h = Changed; if (h != null) h(); }));
      };
      SystemEvents.UserPreferenceChanged += hnd;
    }
    public void Stop() { SystemEvents.UserPreferenceChanged -= hnd; }
  }
  // Pone System.AppUserModel.ID en un .lnk existente (IPropertyStore).
  public static class LinkId {
    [ComImport, Guid("00021401-0000-0000-C000-000000000046")] class CShellLink { }
    [ComImport, Guid("0000010b-0000-0000-C000-000000000046"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IPersistFile {
      void GetClassID(out Guid id);
      [PreserveSig] int IsDirty();
      void Load([MarshalAs(UnmanagedType.LPWStr)] string f, uint mode);
      void Save([MarshalAs(UnmanagedType.LPWStr)] string f, [MarshalAs(UnmanagedType.Bool)] bool remember);
      void SaveCompleted([MarshalAs(UnmanagedType.LPWStr)] string f);
      void GetCurFile([MarshalAs(UnmanagedType.LPWStr)] out string f);
    }
    [StructLayout(LayoutKind.Sequential, Pack = 4)] struct PropKey { public Guid fmtid; public uint pid; }
    [StructLayout(LayoutKind.Explicit, Size = 24)] struct PropVar { [FieldOffset(0)] public ushort vt; [FieldOffset(8)] public IntPtr p; }
    [ComImport, Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
    interface IPropertyStore {
      [PreserveSig] int GetCount(out uint c);
      [PreserveSig] int GetAt(uint i, out PropKey k);
      [PreserveSig] int GetValue(ref PropKey k, out PropVar v);
      [PreserveSig] int SetValue(ref PropKey k, ref PropVar v);
      [PreserveSig] int Commit();
    }
    [DllImport("shell32.dll")] static extern int SHGetPropertyStoreForWindow(IntPtr h, ref Guid riid, [MarshalAs(UnmanagedType.Interface)] out IPropertyStore ps);
    static void Put(IPropertyStore ps, uint pid, string val) {
      PropKey k = new PropKey(); k.fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"); k.pid = pid;
      PropVar v = new PropVar(); v.vt = 31; v.p = Marshal.StringToCoTaskMemUni(val);
      int hr = ps.SetValue(ref k, ref v);
      Marshal.FreeCoTaskMem(v.p);
      if (hr != 0) Marshal.ThrowExceptionForHR(hr);
    }
    // Window properties: AppUserModelID, relaunch command and icon, name. The taskbar button
    // uses this icon when the window does not match a shortcut (for example, opened from the tray task).
    public static void SetWindowProps(IntPtr hwnd, string id, string cmd, string icon, string name) {
      Guid g = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99");
      IPropertyStore ps;
      int hr = SHGetPropertyStoreForWindow(hwnd, ref g, out ps);
      if (hr != 0) Marshal.ThrowExceptionForHR(hr);
      try {
        Put(ps, 5, id); Put(ps, 2, cmd); Put(ps, 3, icon); Put(ps, 4, name);
        ps.Commit();
      } finally { Marshal.ReleaseComObject(ps); }
    }
    // Reads System.AppUserModel.ID of the window (diagnostics).
    public static string GetWindowId(IntPtr hwnd) {
      Guid g = new Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99");
      IPropertyStore ps;
      if (SHGetPropertyStoreForWindow(hwnd, ref g, out ps) != 0) return "";
      try {
        PropKey k = new PropKey(); k.fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"); k.pid = 5;
        PropVar v; if (ps.GetValue(ref k, out v) != 0 || v.vt != 31 || v.p == IntPtr.Zero) return "";
        return Marshal.PtrToStringUni(v.p);
      } finally { Marshal.ReleaseComObject(ps); }
    }
    public static void SetAppId(string lnk, string id) {
      object o = new CShellLink();
      IPersistFile pf = (IPersistFile)o;
      pf.Load(lnk, 2);
      IPropertyStore ps = (IPropertyStore)o;
      PropKey k = new PropKey(); k.fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"); k.pid = 5;
      PropVar v = new PropVar(); v.vt = 31; v.p = Marshal.StringToCoTaskMemUni(id);
      int hr = ps.SetValue(ref k, ref v);
      if (hr == 0) hr = ps.Commit();
      Marshal.FreeCoTaskMem(v.p);
      if (hr != 0) Marshal.ThrowExceptionForHR(hr);
      pf.Save(lnk, true);
    }
  }
}
'@
}

# ---------- Design tokens (copied from the CSS of preview.html) ----------
# Color: '#RRGGBB' or 'r,g,b,alpha'. CornerRadius and Thickness are used as they are.
$TokDark = @{
  Text = '#FFFFFF'; Text2 = '255,255,255,.786'; Text3 = '255,255,255,.544'; TextDis = '255,255,255,.363'
  SubtleHover = '255,255,255,.0605'; SubtlePress = '255,255,255,.0419'
  Card = '255,255,255,.0512'; CardHover = '255,255,255,.0837'; CardStroke = '0,0,0,.1'
  Control = '255,255,255,.0605'; ControlHover = '255,255,255,.0837'; ControlPress = '255,255,255,.0326'
  ControlStroke = '255,255,255,.0698'; ControlStroke2 = '255,255,255,.093'
  Strong = '255,255,255,.544'; Divider = '255,255,255,.0837'
  Accent = '#60CDFF'; AccentHover = '96,205,255,.9'; AccentPress = '96,205,255,.8'; OnAccent = '#000000'; AccentText = '#99EBFF'
  Success = '#6CCB5F'; SuccessBg = '#1E3B26'; Caution = '#FCE100'; CautionBg = '#433519'; CautionLine = '252,225,0,.35'; OnCaution = '#000000'
  Critical = '#FF99A4'; CriticalBg = '#442726'; AttentionBg = '255,255,255,.0326'
  Layer = '58,58,58,.3'; Flyout = '44,44,44,.96'; FlyoutStroke = '0,0,0,.2'
  Dialog = '#2B2B2B'; DialogFoot = '#202020'; Smoke = '0,0,0,.3'
  FocusOuter = '#FFFFFF'; FocusInner = '0,0,0,.7'; WindowStroke = '255,255,255,.08'; MicaSolid = '#202020'
  CloseBg = '#C42B1C'; ClosePress = '196,43,28,.9'; OnClose = '#FFFFFF'
  BrandGold = '#E0A94A'; BrandNode = '#2FBFCC'; BrandSub = '#A9A3C6'; BrandWord = '#F1EFF8'
  RControl = [Windows.CornerRadius]::new(4); ROverlay = [Windows.CornerRadius]::new(8); RPill = [Windows.CornerRadius]::new(8)
  RDetail = [Windows.CornerRadius]::new(8, 0, 0, 0)
  PadPage = [Windows.Thickness]::new(28, 0, 36, 24); PadDlg = [Windows.Thickness]::new(24)
}
$TokLight = @{
  Text = '0,0,0,.896'; Text2 = '0,0,0,.606'; Text3 = '0,0,0,.446'; TextDis = '0,0,0,.361'
  SubtleHover = '0,0,0,.0373'; SubtlePress = '0,0,0,.0241'
  Card = '255,255,255,.7'; CardHover = '249,249,249,.5'; CardStroke = '0,0,0,.0578'
  Control = '255,255,255,.7'; ControlHover = '249,249,249,.5'; ControlPress = '249,249,249,.3'
  ControlStroke = '0,0,0,.0578'; ControlStroke2 = '0,0,0,.1622'
  Strong = '0,0,0,.446'; Divider = '0,0,0,.0803'
  Accent = '#005FB8'; AccentHover = '0,95,184,.9'; AccentPress = '0,95,184,.8'; OnAccent = '#FFFFFF'; AccentText = '#003E92'
  Success = '#0F7B0F'; SuccessBg = '#DFF6DD'; Caution = '#9D5D00'; CautionBg = '#FFF4CE'; CautionLine = '157,93,0,.35'; OnCaution = '#FFFFFF'
  Critical = '#C42B1C'; CriticalBg = '#FDE7E9'; AttentionBg = '246,246,246,.5'
  Layer = '255,255,255,.5'; Flyout = '252,252,252,.96'; FlyoutStroke = '0,0,0,.0578'
  Dialog = '#FFFFFF'; DialogFoot = '#F3F3F3'; Smoke = '0,0,0,.3'
  FocusOuter = '0,0,0,.896'; FocusInner = '#FFFFFF'; WindowStroke = '0,0,0,.1'; MicaSolid = '#F3F3F3'
  CloseBg = '#C42B1C'; ClosePress = '196,43,28,.9'; OnClose = '#FFFFFF'
  BrandGold = '#B8791B'; BrandNode = '#13808C'; BrandSub = '#5A5675'; BrandWord = '#14112F'
  RControl = [Windows.CornerRadius]::new(4); ROverlay = [Windows.CornerRadius]::new(8); RPill = [Windows.CornerRadius]::new(8)
  RDetail = [Windows.CornerRadius]::new(8, 0, 0, 0)
  PadPage = [Windows.Thickness]::new(28, 0, 36, 24); PadDlg = [Windows.Thickness]::new(24)
}
function ConvertTo-Color([string]$s) {
  if ($s.StartsWith('#')) { return [Windows.Media.ColorConverter]::ConvertFromString($s) }
  $p = $s.Split(',')
  $al = [byte][math]::Round([double]::Parse($p[3], [Globalization.CultureInfo]::InvariantCulture) * 255)
  [Windows.Media.Color]::FromArgb($al, [byte]$p[0], [byte]$p[1], [byte]$p[2])
}
function Get-AppsDark {
  $v = (Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name AppsUseLightTheme -ErrorAction SilentlyContinue).AppsUseLightTheme
  return ($v -eq 0)
}

# ---------- Texts (lang\<code>.psd1) ----------
$LangDir = Join-Path $Root 'lang'
$LangCodes = 'es', 'en', 'pt', 'qu', 'fr', 'de', 'it'
$LangName = @{ es = ('Espa' + [char]0xF1 + 'ol'); en = 'English'; pt = ('Portugu' + [char]0xEA + 's'); qu = 'Runasimi (beta)'; fr = ('Fran' + [char]0xE7 + 'ais'); de = 'Deutsch'; it = 'Italiano' }
$Dict = @{}
function Get-Dict([string]$c) {
  if (-not $Dict.ContainsKey($c)) {
    $f = Join-Path $LangDir "$c.psd1"
    $Dict[$c] = if (Test-Path $f) { & { $sb = [scriptblock]::Create([IO.File]::ReadAllText($f)); $sb.CheckRestrictedLanguage([string[]]@(), [string[]]@('null', 'true', 'false'), $false); & $sb } } else { @{} }
  }
  $Dict[$c]
}
function Get-SystemLang {
  $c = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName.ToLowerInvariant()
  if ($c -eq 'quz' -or $c -eq 'quy') { $c = 'qu' }
  if ($LangCodes -contains $c) { $c } else { 'en' }
}
# T(key, @{n=..}): plural 'one|other' when n is given (fr and pt: singular for n<2); missing key -> es -> $fb -> the key
function T([string]$k, $v = $null, [string]$fb = $null) {
  $s = (Get-Dict $script:Lang)[$k]
  if ($s -isnot [string]) { $s = (Get-Dict 'es')[$k] }
  if ($s -isnot [string]) { if ($fb) { $s = $fb } else { return $k } }
  if ($v -and $v.ContainsKey('n') -and $s.Contains('|')) {
    $p = $s.Split('|'); $n = [int]$v.n
    $one = if ($script:Lang -eq 'fr' -or $script:Lang -eq 'pt') { $n -lt 2 } else { $n -eq 1 }
    $s = if ($one) { $p[0] } else { $p[1] }
  }
  if ($v) { $s = [regex]::Replace($s, '\{(\w+)\}', { param($m) $x = $m.Groups[1].Value; if ($v.ContainsKey($x)) { [string]$v[$x] } else { $m.Value } }) }
  $s
}

# ---------- Shared window helpers ----------
function Write-UiLog([string]$msg) {
  try { Add-Content -Path (Join-Path $env:TEMP 'quntur-ui-error.log') -Value ('{0} {1}' -f (Get-Date -f s), $msg) } catch { }
}
function Vis($b) { if ($b) { [Windows.Visibility]::Visible } else { [Windows.Visibility]::Collapsed } }

# ---------- Free RAM (manual, never scheduled) ----------
# Trims the working set of every process it can open (psapi EmptyWorkingSet), then purges the standby list
# (NtSetSystemInformation: SystemMemoryListInformation = 80, MemoryPurgeStandbyList = 4, which needs SeProfileSingleProcessPrivilege).
# Returns the MB of available physical memory gained (never negative). It does not relaunch anything: it throws when not elevated,
# and the callers (window and tray, both already elevated by ui.ps1) show that as a notice. It also runs in a Start-Async runspace.
function Invoke-FreeRam {
  $me = [Security.Principal.WindowsIdentity]::GetCurrent()
  if (-not (New-Object Security.Principal.WindowsPrincipal $me).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { throw 'Free RAM needs administrator rights.' }
  if (-not ('Quntur.Ram' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
namespace Quntur {
  public static class Ram {
    [StructLayout(LayoutKind.Sequential)] struct MemStatus { public uint len, load; public ulong totalPhys, availPhys, totalPage, availPage, totalVirt, availVirt, availExt; }
    [StructLayout(LayoutKind.Sequential, Pack = 1)] struct TokPriv { public int count; public long luid; public int attr; }
    [DllImport("psapi.dll")] static extern bool EmptyWorkingSet(IntPtr h);
    [DllImport("ntdll.dll")] static extern int NtSetSystemInformation(int cls, ref int info, int len);
    [DllImport("kernel32.dll")] static extern bool GlobalMemoryStatusEx(ref MemStatus m);
    [DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool OpenProcessToken(IntPtr p, int access, out IntPtr tok);
    [DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern bool LookupPrivilegeValue(string sys, string name, out long luid);
    [DllImport("advapi32.dll", SetLastError = true)] static extern bool AdjustTokenPrivileges(IntPtr tok, bool disableAll, ref TokPriv n, int len, IntPtr prev, IntPtr retLen);
    public static bool Trim(IntPtr h) { return EmptyWorkingSet(h); }
    public static int PurgeStandby() { int cmd = 4; return NtSetSystemInformation(80, ref cmd, 4); }
    public static ulong AvailBytes() { MemStatus m = new MemStatus(); m.len = 64; GlobalMemoryStatusEx(ref m); return m.availPhys; }
    // TOKEN_ADJUST_PRIVILEGES | TOKEN_QUERY; true only when the privilege was really enabled (ERROR_NOT_ALL_ASSIGNED = 1300 means no).
    public static bool EnablePrivilege(string name) {
      IntPtr tok;
      if (!OpenProcessToken(GetCurrentProcess(), 0x28, out tok)) return false;
      try {
        TokPriv tp = new TokPriv(); tp.count = 1; tp.attr = 2;
        if (!LookupPrivilegeValue(null, name, out tp.luid)) return false;
        return AdjustTokenPrivileges(tok, false, ref tp, 0, IntPtr.Zero, IntPtr.Zero) && Marshal.GetLastWin32Error() == 0;
      }
      finally { CloseHandle(tok); }
    }
  }
}
'@
  }
  if (-not [Quntur.Ram]::EnablePrivilege('SeProfileSingleProcessPrivilege')) { throw 'Could not enable SeProfileSingleProcessPrivilege.' }
  $before = [Quntur.Ram]::AvailBytes()
  foreach ($p in [Diagnostics.Process]::GetProcesses()) {
    try { [void][Quntur.Ram]::Trim($p.Handle) } catch { } finally { $p.Dispose() }
  }
  [void][Quntur.Ram]::PurgeStandby()
  $after = [Quntur.Ram]::AvailBytes()
  if ($after -le $before) { return 0 }
  [int][math]::Round(($after - $before) / 1MB)
}
# ---------- Metrics for the "Before and now" card ----------
# Self-contained on purpose: it runs in a Start-Async runspace. RamMB = RAM in use (total - available), DiskGB = used space of the system drive,
# BootS = duration of the last boot in seconds from the Diagnostics-Performance log (event 100), or $null when that log cannot be read.
function Get-QunturMetrics {
  $os = Get-CimInstance -ClassName Win32_OperatingSystem
  $ram = [int][math]::Round(([double]$os.TotalVisibleMemorySize - [double]$os.FreePhysicalMemory) / 1KB)
  $procs = @(Get-Process).Count
  $drv = $env:SystemDrive; if (-not $drv) { $drv = 'C:' }
  $di = New-Object IO.DriveInfo ($drv.TrimEnd('\') + '\')
  $disk = [math]::Round(($di.TotalSize - $di.TotalFreeSpace) / 1GB, 1)
  $boot = $null
  try {
    $ev = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 1 -ErrorAction Stop
    $d = ([xml]$ev.ToXml()).Event.EventData.Data | Where-Object { $_.Name -eq 'BootTime' } | Select-Object -First 1
    if ($d) { $boot = [math]::Round([double]$d.'#text' / 1000, 1) }
  }
  catch { $boot = $null }
  [pscustomobject]@{ RamMB = $ram; Procs = $procs; DiskGB = $disk; BootS = $boot; Date = (Get-Date).ToString('yyyy-MM-ddTHH:mm:sszzz', [Globalization.CultureInfo]::InvariantCulture) }
}
function Glyph([int]$cp) { [string][char]$cp }
# Loads a window from XAML; the marker <!--@THEME@--> is replaced by theme.xaml (same folder), the one shared resource set.
function Import-QunturXaml([string]$file) {
  $x = [IO.File]::ReadAllText($file, [Text.Encoding]::UTF8)
  $theme = [IO.File]::ReadAllText((Join-Path (Split-Path -Parent $file) 'theme.xaml'), [Text.Encoding]::UTF8)
  [Windows.Markup.XamlReader]::Parse($x.Replace('<!--@THEME@-->', $theme))
}
# Window icon (taskbar and Alt+Tab). WPF reads the PNG frames of the .ico (WIC); if that fails the 256 px PNG is used.
function Set-WindowIcon($win, [string[]]$sources) {
  foreach ($src in $sources) {
    if (-not (Test-Path -LiteralPath $src)) { continue }
    try {
      $fr = [Windows.Media.Imaging.BitmapFrame]::Create([Uri]$src, [Windows.Media.Imaging.BitmapCreateOptions]::None, [Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
      $fr.Freeze(); $win.Icon = $fr; return $true
    } catch { Write-UiLog ('window icon from {0}: {1}' -f $src, $_.Exception.Message) }
  }
  $false
}
# Fills the token brushes into the window (and application) resources, plus the window background and the DWM dark flag.
function Set-ThemeResources($win, [bool]$dark, [bool]$mica) {
  $tk = if ($dark) { $TokDark } else { $TokLight }
  $dicts = @($win.Resources)
  if ([Windows.Application]::Current) { $dicts += [Windows.Application]::Current.Resources }
  foreach ($k in $tk.Keys) {
    $v = $tk[$k]
    if ($v -is [string]) { $v = New-Object Windows.Media.SolidColorBrush (ConvertTo-Color $v); $v.Freeze() }
    $v = $v.PSObject.BaseObject
    foreach ($d in $dicts) { $d[$k] = $v }
  }
  $bg = if ($mica) { [Windows.Media.Brushes]::Transparent } else { $b = New-Object Windows.Media.SolidColorBrush (ConvertTo-Color $tk.MicaSolid); $b.Freeze(); $b }
  $bg = $bg.PSObject.BaseObject
  foreach ($d in $dicts) { $d['WinBg'] = $bg }
  $logo = $win.Resources[$(if ($dark) { 'LogoDark' } else { 'LogoLight' })]
  if ($logo) { foreach ($d in $dicts) { $d['LogoImg'] = $logo } }
  $h = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
  if ($mica -and $h -ne [IntPtr]::Zero) { [void][Quntur.Native]::Mica($h, $dark) }
  elseif ($h -ne [IntPtr]::Zero) { [Quntur.Native]::Dark($h, $dark) }
}
# Mica backdrop (Windows 11 22H2+). Needs the window handle; returns $true when it is active.
function Enable-Backdrop($win, [bool]$dark) {
  $h = (New-Object Windows.Interop.WindowInteropHelper $win).EnsureHandle()
  if ([Environment]::OSVersion.Version.Build -lt 22621) { return $false }
  try {
    $src = [Windows.Interop.HwndSource]::FromHwnd($h)
    $src.CompositionTarget.BackgroundColor = [Windows.Media.Colors]::Transparent
    return [Quntur.Native]::Mica($h, $dark)
  } catch { return $false }
}
# Shortcut target for an app root: the installed edition points at <root>\Quntur.exe (its own icon); anything else at powershell + guardian.ps1 -UI.
function Get-ShortcutSpec([string]$appRoot, [string]$guardian, [string]$icon) {
  $exe = Join-Path $appRoot 'Quntur.exe'
  $ed = ''
  try { $ed = ([IO.File]::ReadAllText((Join-Path $appRoot 'edition.txt'))).Trim().ToLowerInvariant() } catch { }
  if ($ed -eq 'installed' -and (Test-Path -LiteralPath $exe)) { return @{ Target = $exe; Guardian = ''; Icon = ($exe + ',0'); Dir = $appRoot } }
  @{ Target = $PsExe; Guardian = $guardian; Icon = $icon; Dir = $appRoot }
}

# ---------- Scheduled tasks and shortcuts (run in background runspaces: the task modules are slow to load) ----------
$ProbeSb = {
  $r = @{ Task = $false; Tray = $false; OldTask = $false; OldTray = $false }
  try {
    $svc = New-Object -ComObject Schedule.Service; $svc.Connect(); $f = $svc.GetFolder('\')
    foreach ($n in 'Quntur', 'Quntur bandeja') { try { [void]$f.GetTask($n); if ($n -eq 'Quntur') { $r.Task = $true } else { $r.Tray = $true } } catch { } }
    foreach ($n in 'Kuntur', 'Kuntur bandeja') { try { [void]$f.GetTask($n); if ($n -eq 'Kuntur') { $r.OldTask = $true } else { $r.OldTray = $true } } catch { } } # legacy
  } catch { }
  $r
}
$TrayTaskSb = {
  param($guardian, $user)
  $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}" -UI -Tray' -f $guardian)
  $trg = New-ScheduledTaskTrigger -AtLogOn -User $user
  $prn = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
  $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)
  Register-ScheduledTask -TaskName 'Quntur bandeja' -Action $act -Trigger $trg -Principal $prn -Settings $set -Force | Out-Null
}
$UnregSb = { param([string[]]$names) foreach ($n in $names) { Unregister-ScheduledTask -TaskName $n -Confirm:$false -ErrorAction SilentlyContinue } }
$LinkSb = {
  param($lnk, $psExe, $guardian, $icon, $wd)
  $sh = New-Object -ComObject WScript.Shell
  $l = $sh.CreateShortcut($lnk)
  $l.TargetPath = $psExe
  $l.Arguments = $(if ($guardian) { '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -UI' -f $guardian } else { '' })
  $l.IconLocation = $icon; $l.WorkingDirectory = $wd; $l.Description = 'Quntur'
  $l.Save()
  [Quntur.LinkId]::SetAppId($lnk, 'InkaNode.Quntur')
  $b = [IO.File]::ReadAllBytes($lnk); $b[0x15] = $b[0x15] -bor 0x20; [IO.File]::WriteAllBytes($lnk, $b)
}
$UnlinkSb = { param($lnk) Remove-Item -LiteralPath $lnk -Force -ErrorAction SilentlyContinue }
