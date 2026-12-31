Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class WK {
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern IntPtr SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint flags, UIntPtr extra);
  [DllImport("user32.dll")] public static extern bool SetFocus(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern int GetClassName(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowTextLength(IntPtr h);
  public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
}
"@
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$procs = @(Get-Process vodka -ErrorAction SilentlyContinue)
if ($procs.Count -eq 0) { Write-Output "no vodka process"; exit 1 }
Write-Output ("vodka processes: {0}" -f ($procs.Id -join ','))

# Prefer a real window handle; fall back to enumerating top-level windows for the pid.
$best = $null; $bestH = [IntPtr]::Zero
foreach ($p in $procs) {
  $h = $p.MainWindowHandle
  if ($h -eq [IntPtr]::Zero) {
    $found = [IntPtr]::Zero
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
    $h = $found
  }
  Write-Output ("  pid={0} hwnd={1} ws={2}K" -f $p.Id, $h, [int]($p.WorkingSet64/1KB))
  if ($h -ne [IntPtr]::Zero) { $best = $p; $bestH = $h; break }
}
if ($bestH -eq [IntPtr]::Zero) { Write-Output "no window handle found"; exit 1 }

$sb = New-Object System.Text.StringBuilder 512
[void][WK]::GetWindowText($bestH, $sb, 512)
$cn = New-Object System.Text.StringBuilder 256
[void][WK]::GetClassName($bestH, $cn, 256)
Write-Output ("target pid={0} hwnd={1} class='{2}' title='{3}'" -f $best.Id, $bestH, $cn.ToString(), $sb.ToString())

$target = [WK]::GetWindowThreadProcessId($bestH, [ref]0)
$cur    = [WK]::GetCurrentThreadId()

function Grab($tag) {
  $vs = [System.Windows.Forms.SystemInformation]::VirtualScreen
  $bmp = New-Object System.Drawing.Bitmap $vs.Width, $vs.Height
  $g   = [System.Drawing.Graphics]::FromImage($bmp)
  $g.CopyFromScreen($vs.X, $vs.Y, 0, 0, $bmp.Size)
  $path = "C:\Users\akclark\ent-$tag.png"
  $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose()
  $src = [System.Drawing.Image]::FromFile($path)
  $w = [int]($src.Width / 2); $hh = [int]($src.Height / 2)
  $out = New-Object System.Drawing.Bitmap $w, $hh
  $og = [System.Drawing.Graphics]::FromImage($out)
  $og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $og.DrawImage($src, 0, 0, $w, $hh)
  $og.Dispose(); $out.Save("C:\Users\akclark\ent-$tag-small.png", [System.Drawing.Imaging.ImageFormat]::Png)
  $out.Dispose(); $src.Dispose()
  Write-Output ("  captured ent-$tag-small.png ({0}x{1})" -f $w, $hh)
}

Write-Output "=== baseline (before any Enter) ==="
[void][WK]::AttachThreadInput($cur, $target, $true)
if ([WK]::IsIconic($bestH)) { [void][WK]::ShowWindow($bestH, 9) }
[void][WK]::BringWindowToTop($bestH)
[void][WK]::SetForegroundWindow($bestH)
[void][WK]::SetFocus($bestH)
[void][WK]::AttachThreadInput($cur, $target, $false)
Start-Sleep -Milliseconds 1500
Grab "e0"

for ($i = 1; $i -le 5; $i++) {
  [void][WK]::AttachThreadInput($cur, $target, $true)
  [void][WK]::SetForegroundWindow($bestH)
  [void][WK]::SetFocus($bestH)
  [void][WK]::AttachThreadInput($cur, $target, $false)
  Start-Sleep -Milliseconds 400
  [WK]::keybd_event(0x0D, 0x1C, 0, [UIntPtr]::Zero)
  Start-Sleep -Milliseconds 60
  [WK]::keybd_event(0x0D, 0x1C, 0x2, [UIntPtr]::Zero)
  Write-Output ("=== Enter #{0} sent ===" -f $i)
  Start-Sleep -Seconds 4
  Grab ("e{0}" -f $i)
  $sb2 = New-Object System.Text.StringBuilder 512
  [void][WK]::GetWindowText($bestH, $sb2, 512)
  Write-Output ("  title now: '{0}'" -f $sb2.ToString())
  if ($i -eq 2) { Start-Sleep -Seconds 12; Grab "e2late"; Write-Output "  captured ent-e2late-small.png" }
}
Write-Output "done"
