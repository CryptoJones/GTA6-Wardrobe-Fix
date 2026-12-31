# Bring the VODKA window to the foreground for real, then capture the screen.
# SetForegroundWindow alone is ignored because of the Windows foreground lock;
# AttachThreadInput to the target's input thread is what actually wins it.
Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class WF {
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern IntPtr SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowTextLength(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
}
"@
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$procs = Get-Process vodka -ErrorAction SilentlyContinue
if (-not $procs) { Write-Output "no vodka process"; exit 1 }

$best = $null; $bestH = [IntPtr]::Zero
foreach ($p in $procs) {
  $h = $p.MainWindowHandle
  Write-Output ("pid={0} hwnd={1} ws={2}K" -f $p.Id, $h, [int]($p.WorkingSet64/1KB))
  if ($h -ne [IntPtr]::Zero) { $best = $p; $bestH = $h }
}
if ($bestH -eq [IntPtr]::Zero) { Write-Output "no window handle"; exit 1 }

$target = [WF]::GetWindowThreadProcessId($bestH, [ref]0)
$cur    = [WF]::GetCurrentThreadId()
[void][WF]::AttachThreadInput($cur, $target, $true)
if ([WF]::IsIconic($bestH)) { [void][WF]::ShowWindow($bestH, 9) }
[void][WF]::BringWindowToTop($bestH)
[void][WF]::SetForegroundWindow($bestH)
[void][WF]::AttachThreadInput($cur, $target, $false)
Start-Sleep -Milliseconds 1200

$sb = New-Object System.Text.StringBuilder 512
[void][WF]::GetWindowText($bestH, $sb, 512)
Write-Output ("foregrounded pid={0} hwnd={1} title='{2}'" -f $best.Id, $bestH, $sb.ToString())

$vs = [System.Windows.Forms.SystemInformation]::VirtualScreen
Write-Output ("virtual screen {0}x{1} at {2},{3}" -f $vs.Width, $vs.Height, $vs.X, $vs.Y)

$bmp = New-Object System.Drawing.Bitmap $vs.Width, $vs.Height
$g   = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($vs.X, $vs.Y, 0, 0, $bmp.Size)
$bmp.Save("C:\Users\akclark\shot2.png", [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()

# Downscale so the file is small enough to pull back over ssh.
$src = [System.Drawing.Image]::FromFile("C:\Users\akclark\shot2.png")
$w = [int]($src.Width / 2); $hh = [int]($src.Height / 2)
$out = New-Object System.Drawing.Bitmap $w, $hh
$og = [System.Drawing.Graphics]::FromImage($out)
$og.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$og.DrawImage($src, 0, 0, $w, $hh)
$og.Dispose()
$out.Save("C:\Users\akclark\shot2-small.png", [System.Drawing.Imaging.ImageFormat]::Png)
$out.Dispose(); $src.Dispose()
Write-Output ("shot2.png + shot2-small.png written ({0}x{1})" -f $w, $hh)