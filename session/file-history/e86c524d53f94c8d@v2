$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Collections.Generic;

public struct KINPUT {
  public uint type;
  public UIntPtr pad0;
  public ushort wVk;
  public ushort wScan;
  public uint dwFlags;
  public uint time;
  public UIntPtr dwExtraInfo;
  public static int Size { get { return Marshal.SizeOf(typeof(KINPUT)); } }
}

public struct POINT { public int x; public int y; }
public struct RECT  { public int left; public int top; public int right; public int bottom; }

public class WK {
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetFocus(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SetActiveWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool at);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool alt);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern int SendInput(uint n, KINPUT[] a, int sz);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);

  public static List<IntPtr> Found = new List<IntPtr>();
  public static uint FoundPid;

  public static void Enumerate(string cls, uint wantPid) {
    Found.Clear(); FoundPid = 0;
    EnumWindows(delegate(IntPtr h, IntPtr l) {
      StringBuilder s = new StringBuilder(256);
      GetClassNameW(h, s, 256);
      if (s.ToString() == cls) {
        uint p = 0;
        GetWindowThreadProcessId(h, out p);
        if (wantPid == 0 || p == wantPid) { Found.Add(h); FoundPid = p; }
      }
      return true;
    }, IntPtr.Zero);
  }

  public static uint ThreadOf(IntPtr h) {
    if (h == IntPtr.Zero) return 0;
    uint pid = 0;
    uint t = GetWindowThreadProcessId(h, out pid);
    return pid == 0 ? 0 : t;
  }

  public static bool ForceForeground(IntPtr h) {
    if (h == IntPtr.Zero) return false;
    uint cur = GetCurrentThreadId();
    uint fg  = ThreadOf(GetForegroundWindow());
    uint tgt = ThreadOf(h);
    bool a1 = false, a2 = false;
    if (fg != 0 && fg != cur) { a1 = AttachThreadInput(cur, fg, true); }
    if (tgt != 0 && tgt != cur) { a2 = AttachThreadInput(cur, tgt, true); }
    if (IsIconic(h)) ShowWindow(h, 9);
    ShowWindow(h, 5);
    BringWindowToTop(h);
    SetActiveWindow(h);
    keybd_event(0x12, 0x38, 0, UIntPtr.Zero);
    keybd_event(0x12, 0x38, 2, UIntPtr.Zero);
    SetForegroundWindow(h);
    SetFocus(h);
    if (a2) AttachThreadInput(cur, tgt, false);
    if (a1) AttachThreadInput(cur, fg, false);
    if (GetForegroundWindow() == h) return true;
    SwitchToThisWindow(h, true);
    SetForegroundWindow(h);
    SetFocus(h);
    return GetForegroundWindow() == h;
  }

  public static void Key(ushort vk, ushort scan) {
    KINPUT[] d = new KINPUT[1];
    d[0].type = 1; d[0].wVk = vk; d[0].wScan = scan; d[0].dwFlags = 0;
    SendInput(1, d, KINPUT.Size);
    KINPUT[] u = new KINPUT[1];
    u[0].type = 1; u[0].wVk = vk; u[0].wScan = scan; u[0].dwFlags = 2;
    SendInput(1, u, KINPUT.Size);
  }

  public static void Mouse(int x, int y, bool right) {
    POINT p; GetCursorPos(out p);
    SetCursorPos(x, y);
    uint down = right ? 0x0008u : 0x0002u;
    KINPUT[] d = new KINPUT[1];
    d[0].type = 0; d[0].dwFlags = down;
    SendInput(1, d, KINPUT.Size);
    KINPUT[] u = new KINPUT[1];
    u[0].type = 0; u[0].dwFlags = down | 0x0004u;
    SendInput(1, u, KINPUT.Size);
    SetCursorPos(p.x, p.y);
  }

  public static string Title(IntPtr h) {
    StringBuilder s = new StringBuilder(512);
    GetWindowTextW(h, s, 512);
    return s.ToString();
  }

  public static string Rect(IntPtr h) {
    RECT r; GetWindowRect(h, out r);
    return string.Format("({0},{1})-({2},{3})", r.left, r.top, r.right, r.bottom);
  }
}
'@

function Grab([string]$name) {
  $path = "C:\Users\akclark\e3-$name.png"
  $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output ("  captured e3-{0}.png" -f $name)
}

$procs = @(Get-Process vodka -ErrorAction SilentlyContinue)
Write-Output ("vodka pids: " + (($procs | ForEach-Object { $_.Id }) -join ','))
$pid0 = 0
if ($procs.Count -gt 0) { $pid0 = [uint32]$procs[0].Id }

[WK]::Enumerate('sgaWindowClass', $pid0)
Write-Output ("windows of class sgaWindowClass: {0} (pid {1})" -f [WK]::Found.Count, [WK]::FoundPid)
foreach ($h in [WK]::Found) {
  Write-Output ("  hwnd={0} visible={1} title='{2}' rect={3}" -f $h, [WK]::IsWindowVisible($h), [WK]::Title($h), [WK]::Rect($h))
}

$bestH = [IntPtr]::Zero
if ([WK]::Found.Count -gt 0) { $bestH = [WK]::Found[0] }
if ($bestH -eq [IntPtr]::Zero) {
  $bestH = [WK]::GetForegroundWindow()
  Write-Output ("fallback to foreground hwnd={0} title='{1}'" -f $bestH, [WK]::Title($bestH))
}
Write-Output ("target hwnd={0}" -f $bestH)

$rect = New-Object RECT
[void][WK]::GetWindowRect($bestH, [ref]$rect)
$cx = [int](($rect.left + $rect.right) / 2)
$cy = [int](($rect.top + $rect.bottom) / 2)
Write-Output ("window centre = {0},{1}" -f $cx, $cy)

$logSize = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log size at start: {0}" -f $logSize)

$got = [WK]::ForceForeground($bestH)
Start-Sleep -Milliseconds 500
Write-Output ("baseline foreground={0} title='{1}'" -f [WK]::GetForegroundWindow(), [WK]::Title([WK]::GetForegroundWindow()))
Grab "base"

$steps = @(
  @{ n = 'enter';  k = { [WK]::Key(0x0D, 0x1C) } },
  @{ n = 'space';  k = { [WK]::Key(0x20, 0x39) } },
  @{ n = 'a';      k = { [WK]::Key(0x41, 0x1E) } },
  @{ n = 'click';  k = { [WK]::Mouse($cx, $cy, $false) } },
  @{ n = 'rclick'; k = { [WK]::Mouse($cx, $cy, $true) } },
  @{ n = 'esc';    k = { [WK]::Key(0x1B, 0x01) } },
  @{ n = 'enter2'; k = { [WK]::Key(0x0D, 0x1C) } }
)

foreach ($s in $steps) {
  $ok = [WK]::ForceForeground($bestH)
  Start-Sleep -Milliseconds 300
  & $s.k
  Write-Output ("=== {0} (fg={1}) ===" -f $s.n, $ok)
  Start-Sleep -Seconds 5
  $fg = [WK]::GetForegroundWindow()
  Write-Output ("  foreground={0} title='{1}'" -f $fg, [WK]::Title($fg))
  Grab $s.n
}

Write-Output "=== waiting 30s ==="
Start-Sleep -Seconds 30
$fg = [WK]::GetForegroundWindow()
Write-Output ("final foreground={0} title='{1}'" -f $fg, [WK]::Title($fg))
Grab "final"

$logSize2 = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log size at end: {0} (delta {1})" -f $logSize2, ($logSize2 - $logSize))
Set-Content -Path C:\Users\akclark\e3-delta.txt -Value ("{0} {1}" -f $logSize, $logSize2)
Write-Output "done"