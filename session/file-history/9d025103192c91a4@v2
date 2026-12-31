$ErrorActionPreference = 'Continue'
$out = 'C:\Users\akclark\enter8.out'
function Log($m) { Add-Content -Path $out -Value $m }
Set-Content -Path $out -Value '=== enter8 start ==='

Add-Type @"
using System;
using System.Text;
using System.Runtime.InteropServices;
public class W8 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [StructLayout(LayoutKind.Sequential)] public struct KI { public ushort vk; public ushort scan; public ushort flags; public ushort res; }
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool alt);
  [DllImport("user32.dll")] public static extern IntPtr GetFocus();
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, IntPtr[] inputs, int size);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  public delegate bool EnumProc(IntPtr h, IntPtr l);

  public static string Cls(IntPtr h){ var s=new StringBuilder(256); GetClassNameW(h,s,256); return s.ToString(); }
  public static string Ttl(IntPtr h){ var s=new StringBuilder(512); GetWindowTextW(h,s,512); return s.ToString(); }

  private static IntPtr[] Pair(ushort vk, ushort scan, out int sz) {
    sz = Marshal.SizeOf(typeof(KI));
    KI d = new KI(); d.vk = vk; d.scan = scan; d.flags = 0;
    KI u = new KI(); u.vk = vk; u.scan = scan; u.flags = 0x0002;
    IntPtr[] a = new IntPtr[2];
    a[0] = Marshal.AllocHGlobal(sz); Marshal.StructureToPtr(d, a[0], false);
    a[1] = Marshal.AllocHGlobal(sz); Marshal.StructureToPtr(u, a[1], false);
    return a;
  }

  // HOLD the key: the overlay polls GetAsyncKeyState, so an instantaneous
  // down/up pair is invisible to it.
  public static void KeyHold(ushort vk, ushort scan, int holdMs) {
    int sz; IntPtr[] a = Pair(vk, scan, out sz);
    SendInput(1, new IntPtr[]{a[0]}, sz);
    System.Threading.Thread.Sleep(holdMs);
    SendInput(1, new IntPtr[]{a[1]}, sz);
    Marshal.FreeHGlobal(a[0]); Marshal.FreeHGlobal(a[1]);
  }

  public static bool Force(IntPtr hwnd) {
    uint fp; IntPtr fg = GetForegroundWindow();
    uint fth = GetWindowThreadProcessId(fg, out fp);
    uint tth = GetWindowThreadProcessId(hwnd, out fp);
    uint cur = GetCurrentThreadId();
    AttachThreadInput(cur, fth, true);
    AttachThreadInput(cur, tth, true);
    SetForegroundWindow(hwnd);
    int sz; IntPtr[] a = Pair(0x12, 0x38, out sz);
    SendInput(1, new IntPtr[]{a[0]}, sz);
    SendInput(1, new IntPtr[]{a[1]}, sz);
    Marshal.FreeHGlobal(a[0]); Marshal.FreeHGlobal(a[1]);
    SetForegroundWindow(hwnd);
    AttachThreadInput(cur, fth, false);
    AttachThreadInput(cur, tth, false);
    if (GetForegroundWindow() != hwnd) SwitchToThisWindow(hwnd, true);
    System.Threading.Thread.Sleep(250);
    return GetForegroundWindow() == hwnd;
  }
}
"@

Add-Type -AssemblyName System.Drawing

# --- vodka pid ---
$procs = Get-Process vodka -ErrorAction SilentlyContinue
if (-not $procs) { Log 'NO vodka process'; exit 1 }
$vpids = @($procs | ForEach-Object { $_.Id })
Log ("vodka pids: " + ($vpids -join ','))

# --- find the game window: class sgaWindowClass, owned by a vodka pid ---
# ArrayList, not @(): a += inside a .NET-invoked delegate mutates a LOCAL copy.
$found = New-Object System.Collections.ArrayList
$cb = [W8+EnumProc]{
  param($h, $l)
  $p = 0
  [void][W8]::GetWindowThreadProcessId($h, [ref]$p)
  if ($vpids -contains $p) {
    $c = [W8]::Cls($h)
    $r = New-Object W8+RECT
    [void][W8]::GetWindowRect($h, [ref]$r)
    [void]$found.Add([pscustomobject]@{ H=$h; Pid=$p; Cls=$c; Area=($r.R-$r.L)*($r.B-$r.T); Rect=$r })
  }
  return $true
}
[void][W8]::EnumWindows($cb, [IntPtr]::Zero)
foreach ($f in $found) {
  Log ("  win hwnd=" + $f.H.ToInt64() + " pid=" + $f.Pid + " cls='" + $f.Cls + "' area=" + $f.Area)
}

$game = $found | Where-Object { $_.Cls -eq 'sgaWindowClass' } |
        Sort-Object -Property Area -Descending | Select-Object -First 1
if (-not $game) { $game = $found | Sort-Object -Property Area -Descending | Select-Object -First 1 }
$h = $game.H
Log ("game hwnd=" + $h.ToInt64() + " cls='" + $game.Cls + "' area=" + $game.Area)

# --- report child windows (is MENU_CHILD there and does it hold focus?) ---
$kids = New-Object System.Collections.ArrayList
$cb2 = [W8+EnumProc]{
  param($ch, $l)
  $r = New-Object W8+RECT
  [void][W8]::GetWindowRect($ch, [ref]$r)
  [void]$kids.Add([pscustomobject]@{ H=$ch; Cls=[W8]::Cls($ch); Vis=[W8]::IsWindowVisible($ch); Area=($r.R-$r.L)*($r.B-$r.T) })
  return $true
}
[void][W8]::EnumChildWindows($h, $cb2, [IntPtr]::Zero)
Log ("child windows of game hwnd: " + $kids.Count)
foreach ($k in $kids) { Log ("  child hwnd=" + $k.H.ToInt64() + " cls='" + $k.Cls + "' visible=" + $k.Vis + " area=" + $k.Area) }

$ff = [W8]::Force($h)
Log ("baseline ForceForeground=" + $ff)

function Grab($name) {
  $ok = [W8]::Force($h)
  $fg = [W8]::GetForegroundWindow()
  $r = New-Object W8+RECT
  [void][W8]::GetWindowRect($h, [ref]$r)
  $w = $r.R - $r.L; $ht = $r.B - $r.T
  Log ("  [" + $name + "] fg=" + $fg.ToInt64() + " is-game=" + ($fg -eq $h) + " title='" + [W8]::Ttl($h) + "'")
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
  $g.Dispose()
  $png = "C:\Users\akclark\e8-$name.png"
  $bmp.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
  # downscale now so the pull is small
  $tw = 1000; $th = [int]($ht * $tw / $w)
  $t = New-Object System.Drawing.Bitmap $tw, $th
  $g2 = [System.Drawing.Graphics]::FromImage($t)
  $g2.InterpolationMode = 'HighQualityBicubic'
  $g2.DrawImage($bmp, 0, 0, $tw, $th)
  $g2.Dispose(); $bmp.Dispose()
  $t.Save("C:\Users\akclark\e8s-$name.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $t.Dispose()
  Log ("  [" + $name + "] captured " + (Get-Item $png).Length + " bytes png, jpg=" + (Get-Item "C:\Users\akclark\e8s-$name.jpg").Length)
}

Grab 'base'

$steps = @(
  @{ n = 'f10hold'; vk = 0x79; sc = 0x64; hold = 400; settle = 2500 },
  @{ n = 'enter';   vk = 0x0D; sc = 0x1C; hold = 400; settle = 3000 },
  @{ n = 'down';    vk = 0x28; sc = 0x74; hold = 350; settle = 1500 }
)
foreach ($s in $steps) {
  $ok = [W8]::Force($h)
  Log ("=== " + $s.n + " vk=0x{0:x2} hold={1}ms fg-forced={2} ===" -f $s.vk, $s.hold, $ok)
  [W8]::KeyHold([ushort]$s.vk, [ushort]$s.sc, $s.hold)
  Start-Sleep -Milliseconds $s.settle
  Grab $s.n
}

Log '=== settling 25s ==='
Start-Sleep -Seconds 25
Grab 'final'
Log 'done'