using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Threading;

// WeChat can anchor its own popup to Explorer's hidden notification area.
// Run only for the short interval following a tray context click.
internal static class WeChatMenu
{
    [StructLayout(LayoutKind.Sequential)]
    internal struct Rect { public int Left, Top, Right, Bottom; }

    private delegate bool WindowCallback(IntPtr window, IntPtr data);

    [DllImport("user32.dll")] private static extern bool EnumWindows(WindowCallback callback, IntPtr data);
    [DllImport("user32.dll")] private static extern uint GetWindowThreadProcessId(IntPtr window, out int pid);
    [DllImport("user32.dll")] private static extern bool IsWindowVisible(IntPtr window);
    [DllImport("user32.dll")] private static extern bool GetWindowRect(IntPtr window, out Rect bounds);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int GetClassName(IntPtr window, StringBuilder name, int capacity);
    [DllImport("user32.dll", EntryPoint = "GetWindowLongW")]
    private static extern uint GetWindowLong(IntPtr window, int index);
    [DllImport("user32.dll")] private static extern bool SetWindowPos(IntPtr window, IntPtr after,
        int x, int y, int width, int height, uint flags);
    [DllImport("user32.dll")] internal static extern IntPtr SetThreadDpiAwarenessContext(IntPtr context);

    internal static bool Align(HashSet<int> owners, int anchorX, int anchorY, int right, int bottom)
    {
        const uint Caption = 0x00C00000;
        const uint KeepSize = 1, KeepOrder = 4, NoActivate = 16, Async = 0x4000;
        bool moved = false;
        EnumWindows(delegate(IntPtr window, IntPtr data) {
            int pid;
            GetWindowThreadProcessId(window, out pid);
            if (!owners.Contains(pid) || !IsWindowVisible(window)) return true;
            uint style = GetWindowLong(window, -16);
            if ((style & Caption) == Caption) return true;
            // Weixin's Qt menu can be a borderless top-level window without WS_POPUP.
            var name = new StringBuilder(128);
            GetClassName(window, name, name.Capacity);
            string cls = name.ToString();
            bool qtMenu = cls.StartsWith("Qt", StringComparison.Ordinal) &&
                          cls.EndsWith("QWindowPopupSaveBits", StringComparison.Ordinal);
            if (!qtMenu && cls != "#32768" && cls != "WeChatMenuWnd") return true;
            Rect bounds;
            if (!GetWindowRect(window, out bounds)) return true;
            int width = bounds.Right - bounds.Left;
            int height = bounds.Bottom - bounds.Top;
            if (width < 60 || width > 560 || height < 24 || height > 740) return true;

            int x = Math.Max(6, Math.Min(anchorX - width / 2, right - width - 6));
            int y = Math.Max(0, Math.Min(anchorY, bottom - height));
            if (bounds.Left == x && bounds.Top == y) return false;
            moved = SetWindowPos(window, IntPtr.Zero, x, y, 0, 0,
                KeepSize | KeepOrder | NoActivate | Async);
            return !moved;
        }, IntPtr.Zero);
        return moved;
    }

    private static void Main(string[] args)
    {
        int x, y, right, bottom;
        if (args.Length != 4 || !int.TryParse(args[0], out x) || !int.TryParse(args[1], out y) ||
            !int.TryParse(args[2], out right) || !int.TryParse(args[3], out bottom)) return;
        SetThreadDpiAwarenessContext(new IntPtr(-4));
        var owners = new HashSet<int>();
        foreach (string name in new[] { "Weixin", "WeChat" })
            foreach (Process app in Process.GetProcessesByName(name))
                using (app) owners.Add(app.Id);
        if (owners.Count == 0) return;
        // Qt may reposition its menu again once the opening animation finishes.
        int remaining = 48;
        while (remaining-- > 0) {
            if (Align(owners, x, y, right, bottom)) remaining = Math.Min(remaining, 16);
            Thread.Sleep(20);
        }
    }
}
