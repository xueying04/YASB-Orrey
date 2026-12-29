param([switch]$Restore, [switch]$Watch)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class TrayControl {
 public delegate bool Callback(IntPtr h,IntPtr n);
 [DllImport("user32.dll")] static extern bool EnumWindows(Callback cb,IntPtr n);
 [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h,out uint p);
 [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h,out Rect r);
 [DllImport("user32.dll")] static extern bool IsHungAppWindow(IntPtr h);
 [DllImport("user32.dll")] static extern IntPtr FindWindowEx(IntPtr parent,IntPtr after,string cls,string title);
 [DllImport("user32.dll")] static extern int GetSystemMetrics(int i);
 [StructLayout(LayoutKind.Sequential)] public struct Rect { public int x,y,right,bottom; }
 public static bool Ready(uint pid) {
    bool found=false;
    EnumWindows(delegate(IntPtr h,IntPtr n) {
        uint owner; GetWindowThreadProcessId(h,out owner);
        Rect r;
        if(owner==pid && IsWindowVisible(h) && GetWindowRect(h,out r)
           && r.right-r.x >= GetSystemMetrics(0)*0.7 && r.bottom-r.y >= 12
           && r.bottom-r.y < 200 && Math.Abs(r.y)<100 && !IsHungAppWindow(h)) found=true;
        return !found;
    },IntPtr.Zero);
    return found;
 }
 public static void Apply(bool hide) {
    foreach(string cls in new string[]{"Shell_TrayWnd","Shell_SecondaryTrayWnd"}) {
        IntPtr h=IntPtr.Zero;
        while((h=FindWindowEx(IntPtr.Zero,h,cls,null))!=IntPtr.Zero)
            if(IsWindowVisible(h)==hide) ShowWindowAsync(h,hide?0:5);
    }
 }
 [DllImport("user32.dll")] public static extern IntPtr FindWindow(string cls,string title);
 [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr hwnd,int mode);
 [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
 [DllImport("shell32.dll")] public static extern UIntPtr SHAppBarMessage(uint msg,ref Data data);
 [StructLayout(LayoutKind.Sequential)] public struct Data {
 public int size; public IntPtr hwnd; public uint callback,edge; public int left,top,right,bottom; public IntPtr state;
 }
}
"@
$stop=New-Object System.Threading.EventWaitHandle($false, [System.Threading.EventResetMode]::ManualReset, 'Local\OrreryTrayStop')
function Set-TrayMode([bool]$hide) {
    $data=New-Object TrayControl+Data
    $data.size=[Runtime.InteropServices.Marshal]::SizeOf($data)
    $data.hwnd=[TrayControl]::FindWindow('Shell_TrayWnd',$null)
    if ($data.hwnd -eq [IntPtr]::Zero) { return }
    $state=[TrayControl]::SHAppBarMessage(4,[ref]$data).ToUInt32()
    $target=if ($hide) { $state -bor 1 } else { $state -band 2 }
    if ($target -ne $state) {
        $data.state=[IntPtr]$target
        [void][TrayControl]::SHAppBarMessage(10,[ref]$data)
    }
    [TrayControl]::Apply($hide)
}
if ($Restore) {
    [void]$stop.Set()
    Unregister-ScheduledTask -TaskName OrreryHideTaskbar -Confirm:$false -ErrorAction SilentlyContinue
    Remove-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' OrreryHideTaskbar -ErrorAction SilentlyContinue
    Start-Sleep -Milliseconds 900
    Set-TrayMode $false
    return
}
$session=(Get-Process -Id $PID).SessionId
function Test-Bar {
    foreach ($app in (Get-Process yasb -ErrorAction SilentlyContinue)) {
        if ($app.SessionId -eq $session -and [TrayControl]::Ready($app.Id)) { return $true }
    }
    return $false
}
if (!$Watch) {
    "Ready: $(Test-Bar)"
    "Visible: $([TrayControl]::IsWindowVisible([TrayControl]::FindWindow('Shell_TrayWnd',$null)))"
    return
}
$mutex=New-Object System.Threading.Mutex($false,'Local\OrreryTrayWatcher')
try { if (!$mutex.WaitOne(0)) { return } } catch [System.Threading.AbandonedMutexException] {}
$stop.Reset()
try {
    do {
        Set-TrayMode (Test-Bar)
    } while (!$stop.WaitOne(400))
} finally {
    Set-TrayMode $false
    $mutex.ReleaseMutex()
}