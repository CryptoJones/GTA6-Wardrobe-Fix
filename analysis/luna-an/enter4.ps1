$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Collections.Generic;

public struct KI2 {
  public uint type; public UIntPtr pad0; public ushort wVk; public ushort wScan;
  public uint dwFlags; public uint time; public UIntPtr dwExtraInfo;
  public static int Size { get { return Marshal.SizeOf(typeof(KI2)); } }
}
public struct PT2 { public int x; public int y; }
public struct RC2 { public int left; public int top; public int right; public int bottom; }

public class W3 {
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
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
  [DllImport("user32.dll")] public static extern int SendInput(uint n, KI2[] a, int sz);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out PT2 p);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RC2 r);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);

  public static string Title(IntPtr h) {
    if (h == IntPtr.Zero) return "<null>";
    StringBuilder s = new StringBuilder(512); GetWindowTextW(h, s, 512); return s.ToString();
  }
  public static string Cls(IntPtr h) {
    if (h == IntPtr.Zero) return "<null>";
    StringBuilder s = new StringBuilder(256); GetClassNameW(h, s, 256); return s.ToString();
  }
  public static string Rect(IntPtr h) {
    RC2 r; GetWindowRect(h, out r);
    return string.Format("({0},{1})-({2},{3})", r.left, r.top, r.right, r.bottom);
  }
  public static uint PidOf(IntPtr h) { uint p = 0; GetWindowThreadProcessId(h, out p); return p; }
  public static uint ThreadOf(IntPtr h) {
    if (h == IntPtr.Zero) return 0;
    uint pid = 0; uint t = GetWindowThreadProcessId(h, out pid);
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
    KI2[] d = new KI2[1];
    d[0].type = 1; d[0].wVk = vk; d[0].wScan = scan; d[0].dwFlags = 0;
    SendInput(1, d, KI2.Size);
    KI2[] u = new KI2[1];
    u[0].type = 1; u[0].wVk = vk; u[0].wScan = scan; u[0].dwFlags = 2;
    SendInput(1, u, KI2.Size);
  }
  public static void Mouse(int x, int y, bool right) {
    PT2 p; GetCursorPos(out p);
    SetCursorPos(x, y);
    uint down = right ? 0x0008u : 0x0002u;
    KI2[] d = new KI2[1]; d[0].type = 0; d[0].dwFlags = down;
    SendInput(1, d, KI2.Size);
    KI2[] u = new KI2[1]; u[0].type = 0; u[0].dwFlags = down | 0x0004u;
    SendInput(1, u, KI2.Size);
    SetCursorPos(p.x, p.y);
  }
}
'@

function Grab([string]$name) {
  $path = "C:\Users\akclark\e4-$name.png"
  $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output ("  captured e4-{0}.png ({1} bytes)" -f $name, (Get-Item $path).Length)
}

Write-Output "=== vodka processes ==="
$vp = @(Get-Process vodka -ErrorAction SilentlyContinue)
$vpids = @{}
foreach ($p in $vp) { $vpids[[uint32]$p.Id] = $true; Write-Output ("  pid={0} ws={1}K" -f $p.Id, $p.WorkingSet64) }
if ($vp.Count -eq 0) { Write-Output "  NONE"; exit }

Write-Output "=== visible top-level windows (session desktop) ==="
$all = New-Object System.Collections.ArrayList
$cb = [W3+EnumWindowsProc]{
  param($h, $l)
  if ([W3]::IsWindowVisible($h)) { [void]$all.Add($h) }
  return $true
}
[void][W3]::EnumWindows($cb, [IntPtr]::Zero)
Write-Output ("  total visible: {0}" -f $all.Count)
foreach ($h in $all) {
  $c = [W3]::Cls($h); $t = [W3]::Title($h); $p = [W3]::PidOf($h)
  $mark = ''
  if ($vpids.ContainsKey($p)) { $mark = ' <== VODKA' }
  Write-Output ("  hwnd={0} pid={1} cls='{2}' rect={3} title='{4}'{5}" -f $h, $p, $c, [W3]::Rect($h), $t, $mark)
}

# Pick the game window: a VODKA-pid window with the largest area.
$bestH = [IntPtr]::Zero; $bestArea = 0
foreach ($h in $all) {
  $p = [W3]::PidOf($h)
  if (-not $vpids.ContainsKey($p)) { continue }
  $r = New-Object RC2
  [void][W3]::GetWindowRect($h, [ref]$r)
  $area = ($r.right - $r.left) * ($r.bottom - $r.top)
  if ($area -gt $bestArea) { $bestArea = $area; $bestH = $h }
}
Write-Output ("=== game hwnd={0} area={1} cls='{2}' title='{3}' rect={4} ===" -f $bestH, $bestArea, [W3]::Cls($bestH), [W3]::Title($bestH), [W3]::Rect($bestH))

$r = New-Object RC2
[void][W3]::GetWindowRect($bestH, [ref]$r)
$cx = [int](($r.left + $r.right) / 2)
$cy = [int](($r.top + $r.bottom) / 2)

$logSize = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log size at start: {0}" -f $logSize)

$ok = [W3]::ForceForeground($bestH)
Start-Sleep -Milliseconds 800
Write-Output ("baseline fg={0} title='{1}'" -f [W3]::GetForegroundWindow(), [W3]::Title([W3]::GetForegroundWindow()))
Grab "base"

$steps = @(
  @{ n = 'enter';   k = { [W3]::Key(0x0D, 0x1C) } },
  @{ n = 'enter2';  k = { [W3]::Key(0x0D, 0x1C) } },
  @{ n = 'click';   k = { [W3]::Mouse($cx, $cy, $false) } },
  @{ n = 'enter3';  k = { [W3]::Key(0x0D, 0x1C) } }
)
foreach ($s in $steps) {
  $ok = [W3]::ForceForeground($bestH)
  Start-Sleep -Milliseconds 400
  & $s.k
  Write-Output ("=== {0} (fg={1}) ===" -f $s.n, $ok)
  Start-Sleep -Seconds 6
  $fg = [W3]::GetForegroundWindow()
  Write-Output ("  fg={0} title='{1}'" -f $fg, [W3]::Title($fg))
  Grab $s.n
}

Write-Output "=== waiting 45s ==="
Start-Sleep -Seconds 45
$fg = [W3]::GetForegroundWindow()
Write-Output ("final fg={0} title='{1}'" -f $fg, [W3]::Title($fg))
Grab "final"

$logSize2 = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log size at end: {0} (delta {1})" -f $logSize2, ($logSize2 - $logSize))
Write-Output "done"