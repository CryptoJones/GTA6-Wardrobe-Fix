$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Collections.Generic;

public struct KI4 {
  public uint type; public UIntPtr pad0; public ushort wVk; public ushort wScan;
  public uint dwFlags; public uint time; public UIntPtr dwExtraInfo;
  public static int Size { get { return Marshal.SizeOf(typeof(KI4)); } }
}
public struct PT3 { public int x; public int y; }
public struct RC4 { public int left; public int top; public int right; public int bottom; }

public class W7 {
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
  [DllImport("user32.dll")] public static extern int SendInput(uint n, KI4[] a, int sz);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out PT3 p);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RC4 r);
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
    RC4 r; GetWindowRect(h, out r);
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
    KI4[] d = new KI4[1];
    d[0].type = 1; d[0].wVk = vk; d[0].wScan = scan; d[0].dwFlags = 0;
    SendInput(1, d, KI4.Size);
    KI4[] u = new KI4[1];
    u[0].type = 1; u[0].wVk = vk; u[0].wScan = scan; u[0].dwFlags = 2;
    SendInput(1, u, KI4.Size);
  }
  public static void Mouse(int x, int y, bool right) {
    PT3 p; GetCursorPos(out p);
    SetCursorPos(x, y);
    uint down = right ? 0x0008u : 0x0002u;
    KI4[] d = new KI4[1]; d[0].type = 0; d[0].dwFlags = down;
    SendInput(1, d, KI4.Size);
    KI4[] u = new KI4[1]; u[0].type = 0; u[0].dwFlags = down | 0x0004u;
    SendInput(1, u, KI4.Size);
    SetCursorPos(p.x, p.y);
  }
}
'@

function Grab([string]$name) {
  $path = "C:\Users\akclark\e7-$name.png"
  $bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
  $bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)
  $g.Dispose()
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  Write-Output ("  captured e7-{0}.png ({1} bytes)" -f $name, (Get-Item $path).Length)
  Sig $name
}

# A stable screen signature, so a step that changed nothing is visible in the
# log without pulling every PNG. 128x80 greyscale, quantised to 4 bits.
function Sig([string]$name) {
  $bmp = New-Object System.Drawing.Bitmap "C:\Users\akclark\e7-$name.png"
  $th = New-Object System.Drawing.Bitmap 128, 80
  $g = [System.Drawing.Graphics]::FromImage($th)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
  $g.DrawImage($bmp, 0, 0, 128, 80)
  $g.Dispose()
  $sb = New-Object System.Text.StringBuilder
  for ($y = 0; $y -lt 80; $y++) {
    for ($x = 0; $x -lt 128; $x++) {
      $c = $th.GetPixel($x, $y)
      $lum = [int](($c.R * 0.30) + ($c.G * 0.59) + ($c.B * 0.11))
      [void]$sb.Append([string][int]($lum / 16))
    }
  }
  $th.Dispose(); $bmp.Dispose()
  $md5 = [System.Security.Cryptography.MD5]::Create()
  $hash = ($md5.ComputeHash([System.Text.Encoding]::ASCII.GetBytes($sb.ToString())) |
    ForEach-Object { $_.ToString('x2') }) -join ''
  Write-Output ("  sig[{0}] = {1}" -f $name, $hash.Substring(0, 16))
}

Write-Output "=== vodka processes ==="
$vp = @(Get-Process vodka -ErrorAction SilentlyContinue)
$vpids = @{}
foreach ($p in $vp) { $vpids[[uint32]$p.Id] = $true; Write-Output ("  pid={0} ws={1}B" -f $p.Id, $p.WorkingSet64) }
if ($vp.Count -eq 0) { Write-Output "  NONE"; exit }

$all = New-Object System.Collections.ArrayList
$cb = [W7+EnumWindowsProc]{
  param($h, $l)
  if ([W7]::IsWindowVisible($h)) { [void]$all.Add($h) }
  return $true
}
[void][W7]::EnumWindows($cb, [IntPtr]::Zero)
Write-Output ("  total visible: {0}" -f $all.Count)

# Dump EVERY vodka-pid window: the settings menu may own an hwnd of its own
# (mnk.rs:3609 MENU_WINDOW), and a wrong target silently swallows the keys.
Write-Output "=== vodka-pid windows ==="
foreach ($h in $all) {
  $p = [W7]::PidOf($h)
  if (-not $vpids.ContainsKey($p)) { continue }
  $r = New-Object RC4; [void][W7]::GetWindowRect($h, [ref]$r)
  Write-Output ("  hwnd={0} pid={1} cls='{2}' rect={3} title='{4}'" -f $h, $p, [W7]::Cls($h), [W7]::Rect($h), [W7]::Title($h))
}

# The game window is the VODKA-pid window of class sgaWindowClass.
# larp-backdrop is also a VODKA window but is full-desktop and LARGER, so
# largest-area would pick it. Class filter first, largest-non-backdrop as fallback.
function Pick($filterBackdrop) {
  $bestH = [IntPtr]::Zero; $bestArea = 0
  foreach ($h in $all) {
    $p = [W7]::PidOf($h)
    if (-not $vpids.ContainsKey($p)) { continue }
    $c = [W7]::Cls($h)
    if ($filterBackdrop -and $c -eq 'larp-backdrop') { continue }
    $r = New-Object RC4
    [void][W7]::GetWindowRect($h, [ref]$r)
    $area = ($r.right - $r.left) * ($r.bottom - $r.top)
    if ($area -gt $bestArea) { $bestArea = $area; $bestH = $h }
  }
  return @($bestH, $bestArea)
}

$game = $IntPtr::Zero
foreach ($h in $all) {
  $p = [W7]::PidOf($h)
  if (-not $vpids.ContainsKey($p)) { continue }
  if ([W7]::Cls($h) -eq 'sgaWindowClass') { $game = $h; break }
}
$how = 'sgaWindowClass'
if ($game -eq [IntPtr]::Zero) {
  $r2 = Pick $true
  $game = $r2[0]; $how = 'fallback-largest-non-backdrop'
}
$gArea = 0
if ($game -ne [IntPtr]::Zero) {
  $gr = New-Object RC4; [void][W7]::GetWindowRect($game, [ref]$gr)
  $gArea = ($gr.right - $gr.left) * ($gr.bottom - $gr.top)
}
Write-Output ("=== game hwnd={0} area={1} via={2} cls='{3}' title='{4}' rect={5} ===" -f $game, $gArea, $how, [W7]::Cls($game), [W7]::Title($game), [W7]::Rect($game))
if ($game -eq [IntPtr]::Zero) { Write-Output "NO GAME WINDOW"; exit }

$gr = New-Object RC4
[void][W7]::GetWindowRect($game, [ref]$gr)
$cx = [int](($gr.left + $gr.right) / 2)
$cy = [int](($gr.top + $gr.bottom) / 2)

$logSize = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log offset at start: {0}" -f $logSize)

$ok = [W7]::ForceForeground($game)
Start-Sleep -Milliseconds 1500
Write-Output ("baseline fg={0} match={1} title='{2}'" -f [W7]::GetForegroundWindow(), ($ok -and ([W7]::GetForegroundWindow() -eq $game)), [W7]::Title([W7]::GetForegroundWindow()))
Grab "base"

# enter6 pressed F10 first and NOTHING changed, not even the highlight that
# enter5's Enter/click had moved. So this sweep leads with the one key enter5
# proved works (down = navigation), then F10 (the menu TOGGLE, VK 0x79), then
# Enter. If 'down' is also inert, input is not reaching the menu at all and the
# problem is delivery, not the key.
$steps = @(
  @{ n = 'down';   k = { [W7]::Key(0x28, 0x74) }; w = 6 },
  @{ n = 'f10';    k = { [W7]::Key(0x79, 0x64) }; w = 6 },
  @{ n = 'enter';  k = { [W7]::Key(0x0D, 0x1C) }; w = 8 },
  @{ n = 'enter2'; k = { [W7]::Key(0x0D, 0x1C) }; w = 12 }
)
foreach ($s in $steps) {
  $ok = [W7]::ForceForeground($game)
  Start-Sleep -Milliseconds 500
  & $s.k
  Write-Output ("=== {0} fg-forced={1} ===" -f $s.n, $ok)
  Start-Sleep -Seconds $s.w
  $fg = [W7]::GetForegroundWindow()
  Write-Output ("  fg={0} is-game={1} title='{2}'" -f $fg, ($fg -eq $game), [W7]::Title($fg))
  Grab $s.n
}

Write-Output "=== settling 60s ==="
Start-Sleep -Seconds 60
$fg = [W7]::GetForegroundWindow()
Write-Output ("final fg={0} is-game={1} title='{2}'" -f $fg, ($fg -eq $game), [W7]::Title($fg))
Grab "final"

$logSize2 = (Get-Item C:\Users\akclark\p50-run.log).Length
Write-Output ("log offset at end: {0} (delta {1})" -f $logSize2, ($logSize2 - $logSize))
Write-Output "done"