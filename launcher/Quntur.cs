// Quntur launcher. One source, two editions: the app files are embedded as a zip resource ("app.zip") with a root edition.txt.
//   portable : extracts next to the exe (folder "Quntur", fallback %LOCALAPPDATA%\Quntur) and starts guardian.ps1 -UI.
//   installed: Quntur-setup.exe (anywhere else)  -> extracts the zip to %TEMP%\Quntur-setup-<hash> and starts ui\setup.ps1 -Mode Install.
//              <install dir>\Quntur.exe          -> starts <install dir>\guardian.ps1 -UI directly (no extraction).
//              <install dir>\Quntur.exe /uninstall -> copies ui, lang and brand to %TEMP%\Quntur-uninstall-<guid> and starts
//              ui\setup.ps1 -Mode Uninstall from there, then exits (the install folder stays unlocked and can be deleted).
// The UI process gets the exe's own path in the QUNTUR_EXE environment variable (the portable updater replaces that file).
// C# 5 only (csc 4.x). Usage: Quntur.exe [args passed to guardian.ps1]   |   Quntur.exe /extract <dir>   |   Quntur.exe /uninstall
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Security.Cryptography;
using System.Text;
using System.Threading;
using System.Windows.Forms;

[assembly: AssemblyTitle("Quntur")]
[assembly: AssemblyProduct("Quntur")]
[assembly: AssemblyCompany("InkaNode")]
// AssemblyVersion, AssemblyFileVersion and AssemblyInformationalVersion come from the VERSION file: dev\build-exe.ps1 compiles them in from a generated file.

internal static class Program
{
    const string ResName = "app.zip";
    const string StampName = ".quntur-stamp";

    // User data written by the app at runtime: never overwritten, never extracted (root level only).
    static readonly string[] UserData = { "config.json", "estado.json", "revision.json", "registro.jsonl", "guardian.log", "juegos.on", "progreso.json", StampName };

    [STAThread]
    static int Main(string[] args)
    {
        try
        {
            if (args.Length >= 1 && string.Equals(args[0], "/extract", StringComparison.OrdinalIgnoreCase))
            {
                if (args.Length < 2) throw new InvalidOperationException("Usage: Quntur.exe /extract <dir>");
                byte[] zip = ReadZip();
                Extract(zip, Path.GetFullPath(args[1]), false);
                return 0;
            }

            string exePath = Assembly.GetExecutingAssembly().Location;
            string exeDir = Path.GetDirectoryName(exePath);
            byte[] data = ReadZip();
            string stamp = Hash(data);

            if (ReadEdition(data) == "installed")
            {
                if (args.Length >= 1 && string.Equals(args[0], "/uninstall", StringComparison.OrdinalIgnoreCase))
                {
                    Uninstall(exeDir, data);
                    return 0;
                }
                if (IsInstalledCopy(exeDir))
                {
                    Launch(exeDir, args, exePath);
                    return 0;
                }
                Setup(data, stamp, exePath);
                return 0;
            }

            // Portable edition: unchanged behavior.
            string dir = ChooseDir(exeDir);
            EnsureExtracted(data, dir, stamp, "guardian.ps1");
            Launch(dir, args, exePath);
            return 0;
        }
        catch (Exception ex)
        {
            MessageBox.Show("Quntur could not start.\n\n" + ex.Message, "Quntur", MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }

    // Extracts under the process-wide mutex, only when the package changed (stamp) or the sentinel file is missing.
    static void EnsureExtracted(byte[] data, string dir, string stamp, string sentinel)
    {
        bool created;
        using (Mutex m = new Mutex(false, "Local\\Quntur.Extract", out created))
        {
            bool got = false;
            try { got = m.WaitOne(30000); }
            catch (AbandonedMutexException) { got = true; }
            if (!got) throw new TimeoutException("Another Quntur is still unpacking its files. Try again in a moment.");
            if (got)
            {
                try
                {
                    Directory.CreateDirectory(dir);
                    string stampFile = Path.Combine(dir, StampName);
                    string old = File.Exists(stampFile) ? File.ReadAllText(stampFile).Trim() : "";
                    if (old != stamp || !File.Exists(Path.Combine(dir, sentinel)))
                    {
                        Extract(data, dir, true);
                        File.WriteAllText(stampFile, stamp);
                    }
                }
                finally { m.ReleaseMutex(); }
            }
        }
    }

    // "portable" or "installed" (the root edition.txt of the embedded zip); anything else counts as portable.
    static string ReadEdition(byte[] data)
    {
        using (ZipArchive zip = new ZipArchive(new MemoryStream(data), ZipArchiveMode.Read))
        {
            ZipArchiveEntry e = zip.GetEntry("edition.txt");
            if (e == null) return "portable";
            using (StreamReader r = new StreamReader(e.Open(), Encoding.ASCII))
            {
                string v = r.ReadToEnd().Trim().ToLowerInvariant();
                return v == "installed" ? "installed" : "portable";
            }
        }
    }

    // The exe runs from an installed copy: guardian.ps1 and an edition.txt that says "installed" sit next to it.
    static bool IsInstalledCopy(string exeDir)
    {
        try
        {
            if (!File.Exists(Path.Combine(exeDir, "guardian.ps1"))) return false;
            string ed = Path.Combine(exeDir, "edition.txt");
            return File.Exists(ed) && File.ReadAllText(ed).Trim().ToLowerInvariant() == "installed";
        }
        catch { return false; }
    }

    // The downloaded Quntur-setup.exe: unpack the package to a temp folder and open the installer window from there.
    static void Setup(byte[] data, string stamp, string exePath)
    {
        string tmp = Path.Combine(Path.GetTempPath(), "Quntur-setup-" + stamp.Substring(0, 12));
        EnsureExtracted(data, tmp, stamp, Path.Combine("ui", "setup.ps1"));
        StartSetup(tmp, "-Mode Install -Source " + Quote(exePath));
    }

    // <install dir>\Quntur.exe /uninstall: the window runs from a temp copy so the install folder is not locked while it is deleted.
    static void Uninstall(string exeDir, byte[] data)
    {
        if (!File.Exists(Path.Combine(exeDir, "guardian.ps1")))
            throw new InvalidOperationException("This is not an installed Quntur folder (guardian.ps1 not found in " + exeDir + ").");
        string tmp = Path.Combine(Path.GetTempPath(), "Quntur-uninstall-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(tmp);
        if (File.Exists(Path.Combine(exeDir, "ui", "setup.ps1")))
        {
            foreach (string d in new string[] { "ui", "lang", "brand" })
                if (Directory.Exists(Path.Combine(exeDir, d))) CopyDir(Path.Combine(exeDir, d), Path.Combine(tmp, d));
        }
        else Extract(data, tmp, false); // broken install: the embedded package has everything the window needs
        if (!File.Exists(Path.Combine(tmp, "ui", "setup.ps1")))
            throw new FileNotFoundException("The uninstaller window files are missing.", Path.Combine(tmp, "ui", "setup.ps1"));
        StartSetup(tmp, "-Mode Uninstall -Dir " + Quote(exeDir));
    }

    static void CopyDir(string from, string to)
    {
        Directory.CreateDirectory(to);
        foreach (string f in Directory.GetFiles(from)) File.Copy(f, Path.Combine(to, Path.GetFileName(f)), true);
        foreach (string d in Directory.GetDirectories(from)) CopyDir(d, Path.Combine(to, Path.GetFileName(d)));
    }

    static string PowerShellPath()
    {
        string ps = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
        return File.Exists(ps) ? ps : "powershell.exe";
    }

    static void StartSetup(string root, string extraArgs)
    {
        string script = Path.Combine(root, "ui", "setup.ps1");
        string a = "-NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File " + Quote(script) + " " + extraArgs;
        ProcessStartInfo psi = new ProcessStartInfo(PowerShellPath(), a);
        psi.WorkingDirectory = Environment.SystemDirectory; // never the temp copy: it is deleted when the window closes
        psi.UseShellExecute = false;
        psi.CreateNoWindow = true;
        psi.WindowStyle = ProcessWindowStyle.Hidden;
        Process.Start(psi);
    }

    static string ChooseDir(string exeDir)
    {
        string near = Path.Combine(exeDir, "Quntur");
        if (IsWritable(near)) return near;
        string local = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Quntur");
        if (IsWritable(local)) return local;
        throw new IOException("No writable folder: " + near + " / " + local);
    }

    static bool IsWritable(string dir)
    {
        try
        {
            Directory.CreateDirectory(dir);
            string probe = Path.Combine(dir, ".w" + Guid.NewGuid().ToString("N"));
            File.WriteAllText(probe, "x");
            File.Delete(probe);
            return true;
        }
        catch { return false; }
    }

    static byte[] ReadZip()
    {
        using (Stream s = Assembly.GetExecutingAssembly().GetManifestResourceStream(ResName))
        {
            if (s == null) throw new InvalidOperationException("Embedded app package not found.");
            using (MemoryStream ms = new MemoryStream())
            {
                s.CopyTo(ms);
                return ms.ToArray();
            }
        }
    }

    static string Hash(byte[] data)
    {
        using (SHA256 sha = SHA256.Create())
        {
            StringBuilder sb = new StringBuilder();
            foreach (byte b in sha.ComputeHash(data)) sb.Append(b.ToString("x2"));
            return sb.ToString();
        }
    }

    static void Extract(byte[] data, string dir, bool atomic)
    {
        Directory.CreateDirectory(dir);
        string root = dir.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
        using (ZipArchive zip = new ZipArchive(new MemoryStream(data), ZipArchiveMode.Read))
        {
            foreach (ZipArchiveEntry e in zip.Entries)
            {
                if (e.FullName.EndsWith("/") || e.Name.Length == 0) continue;
                string rel = e.FullName.Replace('/', Path.DirectorySeparatorChar);
                string dst = Path.GetFullPath(Path.Combine(dir, rel));
                if (!dst.StartsWith(root, StringComparison.OrdinalIgnoreCase)) continue; // zip-slip guard
                if (Array.IndexOf(UserData, rel) >= 0 || rel.EndsWith(".log", StringComparison.OrdinalIgnoreCase)) continue;
                Directory.CreateDirectory(Path.GetDirectoryName(dst));
                if (atomic)
                {
                    string tmp = dst + ".tmp";
                    e.ExtractToFile(tmp, true);
                    if (File.Exists(dst)) File.Delete(dst);
                    File.Move(tmp, dst);
                }
                else e.ExtractToFile(dst, true);
            }
        }
    }

    static string Quote(string a)
    {
        if (a.Length > 0 && a.IndexOfAny(new char[] { ' ', '\t', '"' }) < 0) return a;
        StringBuilder sb = new StringBuilder("\"");
        int bs = 0;
        foreach (char c in a)
        {
            if (c == '\\') { bs++; continue; }
            if (c == '"') { sb.Append('\\', bs * 2 + 1); sb.Append('"'); }
            else { sb.Append('\\', bs); sb.Append(c); }
            bs = 0;
        }
        sb.Append('\\', bs * 2);
        sb.Append('"');
        return sb.ToString();
    }

    static void Launch(string dir, string[] args, string exePath)
    {
        List<string> a = new List<string>();
        a.Add("-NoProfile"); a.Add("-ExecutionPolicy"); a.Add("Bypass"); a.Add("-WindowStyle"); a.Add("Hidden");
        a.Add("-File"); a.Add(Quote(Path.Combine(dir, "guardian.ps1"))); a.Add("-UI");
        foreach (string x in args) a.Add(Quote(x));
        ProcessStartInfo psi = new ProcessStartInfo(PowerShellPath(), string.Join(" ", a.ToArray()));
        psi.WorkingDirectory = dir;
        psi.UseShellExecute = false;
        psi.EnvironmentVariables["QUNTUR_EXE"] = exePath;
        psi.CreateNoWindow = true;
        psi.WindowStyle = ProcessWindowStyle.Hidden;
        Process.Start(psi);
    }
}
