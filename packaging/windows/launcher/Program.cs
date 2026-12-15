using System.Diagnostics;
using System.IO.Compression;
using System.Reflection;
using System.Security.Cryptography;

// Single-file launcher: unpacks the embedded Flutter app (exe + DLLs + data)
// once per version into a local cache, then runs it.
static class Program
{
    const string AppExe = "kitty_form_management.exe";
    const string DoneMarker = ".complete";

    [STAThread]
    static int Main(string[] args)
    {
        var extractOnly = args.Contains("--kfm-extract-only"); // used by tests
        var appArgs = args.Where(a => a != "--kfm-extract-only").ToArray();

        using var zip = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.zip")
            ?? throw new InvalidOperationException("embedded app.zip missing");

        // Cache folder per build: first 16 hex chars of the zip's SHA-256.
        string version;
        using (var sha = SHA256.Create())
            version = Convert.ToHexString(sha.ComputeHash(zip))[..16];
        zip.Position = 0;

        var baseDir = Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData);
        if (string.IsNullOrEmpty(baseDir)) baseDir = Path.GetTempPath();
        var root = Path.Combine(baseDir, "KittyFormManagement", "runtime");
        var dir = Path.Combine(root, version);

        if (!File.Exists(Path.Combine(dir, DoneMarker)))
        {
            Directory.CreateDirectory(root);
            if (Directory.Exists(dir)) Directory.Delete(dir, true); // incomplete earlier attempt
            var tmp = $"{dir}.tmp-{Environment.ProcessId}";
            using (var archive = new ZipArchive(zip, ZipArchiveMode.Read))
                archive.ExtractToDirectory(tmp, overwriteFiles: true);
            File.WriteAllText(Path.Combine(tmp, DoneMarker), version);
            try { Directory.Move(tmp, dir); }
            catch (IOException) { TryDelete(tmp); } // another instance finished first

            // Remove caches of older versions.
            foreach (var old in Directory.GetDirectories(root))
                if (!string.Equals(old, dir, StringComparison.OrdinalIgnoreCase) && !old.Contains(".tmp-"))
                    TryDelete(old);
        }

        if (extractOnly)
        {
            Console.WriteLine(dir);
            return 0;
        }

        var psi = new ProcessStartInfo(Path.Combine(dir, AppExe))
        {
            UseShellExecute = false,
            WorkingDirectory = dir,
        };
        foreach (var a in appArgs) psi.ArgumentList.Add(a);
        using var app = Process.Start(psi)!;
        app.WaitForExit();
        return app.ExitCode;
    }

    static void TryDelete(string path)
    {
        try { Directory.Delete(path, true); } catch { /* in use; try next time */ }
    }
}
