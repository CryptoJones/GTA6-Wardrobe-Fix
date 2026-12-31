Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Best effort: bring the game window forward so the capture is of the game,
# not of whatever console window happens to be on top.
try {
  Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class W3 {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
}
'@
  foreach ($p in (Get-Process vodka -ErrorAction SilentlyContinue)) {
    $h = $p.MainWindowHandle
    if ($h -ne 0) {
      [void][W3]::ShowWindow($h, 9)
      [void][W3]::SetForegroundWindow($h)
      Write-Output ("foregrounded pid={0} hwnd={1}" -f $p.Id, $h)
    } else {
      Write-Output ("pid={0} has no window handle in this session" -f $p.Id)
    }
  }
} catch { Write-Output ("foreground step failed: " + $_.Exception.Message) }

Start-Sleep -Milliseconds 700

$b = [System.Windows.Forms.SystemInformation]::VirtualScreen
$bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($b.Left, $b.Top, 0, 0, $bmp.Size)
$g.Dispose()

$raw = "C:\Users\akclark\shot.png"
if (Test-Path $raw) { Remove-Item $raw -Force }
$bmp.Save($raw, [System.Drawing.Imaging.ImageFormat]::Png)

# Brightness stats, subsampled every 4th pixel: is there ANY content here?
$rect = New-Object System.Drawing.Rectangle 0,0,$bmp.Width,$bmp.Height
$d = $bmp.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$bytes = New-Object byte[] ($d.Stride * $d.Height)
[System.Runtime.InteropServices.Marshal]::Copy($d.Scan0, $bytes, 0, $bytes.Length)
$bmp.UnlockBits($d)

$sum = 0.0; $max = 0; $bright = 0; $n = 0
for ($i = 0; $i -lt $bytes.Length; $i += 16) {
  $v = [Math]::Max($bytes[$i+2], [Math]::Max($bytes[$i+1], $bytes[$i]))
  $sum += $v; if ($v -gt $max) { $max = $v }
  if ($v -gt 40) { $bright++ }
  $n++
}
Write-Output ("sampled={0} meanLuma={1:N1} brightest={2} pctAbove40={3:P1}" -f $n, ($sum/[double]$n), $max, ($bright/[double]$n))

# x5 linear boost through a colour matrix (no per-pixel loop) so a dark UI is readable.
$ia = New-Object System.Drawing.Imaging.ImageAttributes
$cm = New-Object double[] 20
$cm[0] = 5.0; $cm[6] = 5.0; $cm[12] = 5.0; $cm[15] = 1.0
$ia.SetColorMatrix((New-Object System.Drawing.Imaging.ColorMatrix(,$cm)))

$bmp2 = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g2 = [System.Drawing.Graphics]::FromImage($bmp2)
$g2.DrawImage($bmp, (New-Object System.Drawing.Rectangle 0,0,$b.Width,$b.Height), $rect, [System.Drawing.GraphicsUnit]::Pixel, $ia)
$g2.Dispose()

$boost = "C:\Users\akclark\shot-boost.png"
if (Test-Path $boost) { Remove-Item $boost -Force }
$bmp2.Save($boost, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose(); $bmp2.Dispose()

Write-Output ("raw={0}B boost={1}B screen={2}x{3}" -f (Get-Item $raw).Length, (Get-Item $boost).Length, $b.Width, $b.Height)