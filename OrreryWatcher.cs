using System;
using System.Diagnostics;
using System.IO;

internal static class OrreryWatcher
{
    static int Main()
    {
        string folder = AppDomain.CurrentDomain.BaseDirectory;
        var start = new ProcessStartInfo {
            FileName = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"),
            Arguments = "-NoProfile -NonInteractive -File \"" + Path.Combine(folder, "OrreryTaskbar.ps1") + "\" -Watch",
            UseShellExecute = false,
            CreateNoWindow = true,
            WorkingDirectory = folder
        };
        using (var worker = Process.Start(start)) {
            worker.WaitForExit();
            return worker.ExitCode;
        }
    }
}
