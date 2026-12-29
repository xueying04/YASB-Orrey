using System;
using System.Runtime.InteropServices;
using System.Threading;

internal static class RestoreWindow
{
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr hwnd);
    [DllImport("user32.dll")] static extern bool ShowWindowAsync(IntPtr hwnd, int command);
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr hwnd);
    [DllImport("user32.dll")] static extern bool IsWindow(IntPtr hwnd);

    static void Main(string[] args)
    {
        long value;
        if (args.Length < 1 || !long.TryParse(args[0], out value) || value <= 0) return;
        IntPtr hwnd = new IntPtr(value);
        if (!IsWindow(hwnd)) return;
        if (args.Length == 2 && args[1] == "minimize") {
            const int SW_MINIMIZE = 6;
            ShowWindowAsync(hwnd, SW_MINIMIZE);
            return;
        }
        if (IsIconic(hwnd)) {
            const int SW_RESTORE = 9;
            ShowWindowAsync(hwnd, SW_RESTORE);
            for (int i = 0; i < 25 && IsIconic(hwnd); i++) Thread.Sleep(12);
        }
        if (IsWindow(hwnd) && !IsIconic(hwnd)) SetForegroundWindow(hwnd);
    }
}
