Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;

[StructLayout(LayoutKind.Sequential)]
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

public class WK {
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, KINPUT[] a, int cb);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern IntPtr GetFocus();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")] public static extern IntPtr SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SetFocus(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SetActiveWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool PostMessage(IntPtr h, uint msg, IntPtr wp, IntPtr lp);
  [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool altTab);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int left, top, right, bottom; }
  public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);

  public static string Title(IntPtr h) {
    if (h == IntPtr.Zero) return "(null)";
    StringBuilder s = new StringBuilder(512);
    GetWindowText(h, s, 512);
    return s.ToString();
  }
  public static uint ThreadOf(IntPtr h) {
    if (h == IntPtr.Zero) return 0;
    uint pid = 0;
    uint t = GetWindowThreadProcessId(h, out pid);
    return pid == 0 ? 0 : t;
  }
  public static void KeyDown(ushort vk, ushort scan) {
    KINPUT[] a = new KINPUT[1];
    a[0].type = 1; a[0].wVk = vk; a[0].wScan = scan; a[0].dwFlags = 0;
    SendInput(1, a, KINPUT.Size);
  }
  public static void KeyUp(ushort vk, ushort scan) {
    KINPUT[] a = new KINPUT[1];
    a[0].type = 1; a[0].wVk = vk; a[0].wScan = scan; a[0].dwFlags = 2;
    SendInput(1, a, KINPUT.Size);
  }
  // Force a window to the foreground, bypassing the Windows foreground lock by
  // attaching this thread's input queue to whichever thread currently owns the
  // foreground, then nudging the shell with an alt press.
  public static bool ForceForeground(IntPtr h) {
    uint cur = GetCurrentThreadId();
    uint fg  = ThreadOf(GetForegroundWindow());
    uint tgt = ThreadOf(h);
    bool a1 = false, a2 = false;
    if (fg != 0 && fg != cur) { a1 = AttachThreadInput(cur, fg, true); }
    if (tgt != 0 && tgt != cur) { a2 = AttachThreadInput(cur, tgt, true); }
    if (IsIconic(h)) ShowWindow(h, 9);
    ShowWindow(h, 5);            // SW_SHOW
    BringWindowToTop(h);
    SetActiveWindow(h);
    keybd_event(0x12, 0x38, 0, UIntPtr.Zero);      // alt down
    keybd_event(0x12, 0x38, 2, UIntPtr.Zero);      // alt up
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
}
"@
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$procs = @(Get-Process vodka -ErrorAction SilentlyContinue)
if ($procs.Count -eq 0) { Write-Output "no vodka process"; exit 1 }
Write-Output ("vodka processes: {0}" -f ($procs.Id -join ','))

$best = $null; $bestH = [IntPtr]::Zero
foreach ($p in $procs) {
  $h = $p.MainWindowHandle
  if ($h -eq [IntPtr]::Zero) {
    $script:found = [IntPtr]::Zero
    $cb = [WK+EnumWindowsProc]{
      param($hh, $lp)
      $wp = 0u
      [void][WK]::GetWindowThreadProcessId($hh, [ref]$wp)
      if ($wp -eq $p.Id -and [WK]::IsWindowVisible($hh) -and [WK]::GetWindowTextLength($hh) -gt 0) {
        $script:found = $hh; return $false
      }
      return $true
    }
    [void][WK]::EnumWindows($cb, [IntPtr]::Zero)
    $h = $script:found
  }
  Write-Output ("  pid={0} hwnd={1} ws={2}K" -f $p.Id, $h, [int]($p.WorkingSet64/1KB))
  if ($h -ne [IntPtr]::Zero) { $best = $p; $bestH = $h; break }
}
if ($bestH -eq [IntPtr]::Zero) { Write-Output "no window handle found"; exit 1 }

$cn = New-Object System.Text.StringBuilder 256
[void][WK]::GetClassName($bestH, $cn, 256)
$r = New-Object WK+RECT
[void][WK]::GetWindowRect($bestH, [ref]$r)
Write-Output ("target pid={0} hwnd={1} class='{2}' rect=({3},{4})-({5},{6})" -f $best.Id, $bestH, $cn.ToString(), $r.left, $r.top, $r.right, $r.bottom)
Write-Output ("title: '{0}'" -f [WK]::Title($bestH))

function Grab($tag) {
  $vs = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $vs.Width, $vs.Height
  $g   = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($vs.X, $vs.Y, 0, 0, $bmp.Size)
  $path = "C:\Users\akclark\ent2-$tag.png"
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  $src = [System.Drawing.Image]::FromFile($path)
  $w = [int]($src.Width / 2); $hh = [int]($src.Height / 2)
  $out = New-Object System.Drawing.Bitmap $w, $hh
  $og = [System.Drawing.Graphics]::FromImage($out)
  $og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $og.DrawImage($src, 0, 0, $w, $hh)
  $og.Dispose(); $out.Save("C:\Users\akclark\ent2-$tag-small.png", [System.Drawing.Imaging.ImageFormat]::Png)
  $out.Dispose(); $src.Dispose()
  Write-Output ("  captured ent2-$tag-small.png")
}

function State($tag) {
  $fg = [WK]::GetForegroundWindow()
  $fo = [WK]::GetFocus()
  Write-Output ("  [{0}] foreground={1} '{2}' | focus={3} | game-title='{4}'" -f `
    $tag, $fg, [WK]::Title($fg), $fo, [WK]::Title($bestH))
  return ($fg -eq $bestH)
}

Write-Output "=== baseline ==="
[void][WK]::ForceForeground($bestH)
Start-Sleep -Milliseconds 1200
State "baseline"
Grab "e0"

$ok = $false
for ($i = 1; $i -le 6; $i++) {
  $got = [WK]::ForceForeground($bestH)
  Start-Sleep -Milliseconds 350
  $hasFocus = State ("pre{0}" -f $i)
  [WK]::KeyDown(0x0D, 0x1C)
  Start-Sleep -Milliseconds 70
  [WK]::KeyUp(0x0D, 0x1C)
  Write-Output ("=== Enter #{0} via SendInput (ForceForeground={1}, hasFocus={2}) ===" -f $i, $got, $hasFocus)
  if ($hasFocus) { $ok = $true }
  # Belt and braces: also post the key straight to the window, which does not
  # need focus at all. Harmless if the game reads the input queue instead.
  [void][WK]::PostMessage($bestH, 0x0100, [IntPtr]0x0D, [IntPtr]0x001C0001)
  [void][WK]::PostMessage($bestH, 0x0101, [IntPtr]0x0D, [IntPtr]0xC01C0001)
  Start-Sleep -Seconds 4
  Grab ("e{0}" -f $i)
  State ("post{0}" -f $i)
}

Write-Output ("sendinput ever had focus: {0}" -f $ok)
Write-Output "=== waiting 40s for the title to load ==="
Start-Sleep -Seconds 40
[void][WK]::ForceForeground($bestH)
Start-Sleep -Seconds 2
State "final"
Grab "final"
Write-Output "done"