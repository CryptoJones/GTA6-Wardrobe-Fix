$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern IntPtr PrintWindow(IntPtr h, IntPtr hdc, uint f);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("kernel32.dll")] public static extern int GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool at);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
}
"@
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
}
"@
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class SK {
  [StructLayout(LayoutKind.Sequential)]
  public struct KI { public ushort vk; public ushort scan; public uint flags; public uint time; public uint extra; }
  [StructLayout(LayoutKind.Sequential)]
  public struct INPUTK { public uint type; public uint pad; public KI ki; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUTK[] a, int sz);
}
"@

$found = New-Object System.Collections.ArrayList
$cb = [CB+EnumProc]{
  param($h,$l)
  $sb = New-Object System.Text.StringBuilder 256
  [void][W]::GetClassNameW($h,$sb,256)
  if ($sb.ToString() -eq 'sgaWindowClass') {
    $r = New-Object W+RECT
    [void][W]::GetWindowRect($h,[ref]$r)
    $a = ($r.R - $r.L) * ($r.B - $r.T)
    [void]$found.Add(@($h,$a))
  }
  return $true
}
[void][CB]::EnumWindows($cb,[IntPtr]::Zero)
if ($found.Count -eq 0) { Write-Output "no game window"; exit }
$best = $found | Sort-Object { $_[1] } -Descending | Select-Object -First 1
$game = [IntPtr]$best[0]
$pidv = 0; [void][W]::GetWindowThreadProcessId($game,[ref]$pidv)
Write-Output "pid=$pidv game=$game"

$sb = New-Object System.Text.StringBuilder 512
[void][W]::GetWindowTextW($game,$sb,512)
Write-Output ("caption BEFORE = [" + $sb.ToString() + "]")

$me = [W]::GetCurrentThreadId()
$tidT = [W]::GetWindowThreadProcessId($game,[ref]$pidv)
[void][W]::AttachThreadInput($me,$tidT,$true)
[void][W]::SetForegroundWindow($game)
Start-Sleep -Milliseconds 700
Write-Output ("fg=" + ([W]::GetForegroundWindow() -eq $game))

$r = New-Object W+RECT
[void][W]::GetWindowRect($game,[ref]$r)
$WW = $r.R - $r.L; $HH = $r.B - $r.T
Write-Output "win=${WW}x${HH}"

function Grab() {
  $rr = New-Object W+RECT
  [void][W]::GetWindowRect($script:game,[ref]$rr)
  $w = $rr.R - $rr.L; $h = $rr.B - $rr.T
  $bmp = New-Object System.Drawing.Bitmap($w,$h,[System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  [void][W]::PrintWindow($script:game,$hdc,2)
  $g.ReleaseHdc($hdc); $g.Dispose()
  return $bmp
}

function Key($vk,$scan,$ms) {
  $down = New-Object SK+INPUTK
  $down.type = 1; $down.ki.vk = $vk; $down.ki.scan = $scan
  $up = New-Object SK+INPUTK
  $up.type = 2; $up.ki.vk = $vk; $up.ki.scan = $scan
  $arr = New-Object 'SK+INPUTK[]' 2
  $arr[0] = $down; $arr[1] = $up
  [void][SK]::SendInput(2,$arr,[Runtime.InteropServices.Marshal]::SizeOf($down))
  Start-Sleep -Milliseconds $ms
}

function ImgDiff($a,$b,$thr) {
  $wa = $a.Width; $ha = $a.Height
  $ra = New-Object System.Drawing.Rectangle(0,0,$wa,$ha)
  $ba = $a.LockBits($ra, 'ReadOnly','Format32bppArgb')
  $bb = $b.LockBits($ra, 'ReadOnly','Format32bppArgb')
  $na = $wa*$ha*4
  $pa = New-Object byte[] $na
  $pb = New-Object byte[] $na
  [Runtime.InteropServices.Marshal]::Copy($ba.Scan0,$pa,0,$na)
  [Runtime.InteropServices.Marshal]::Copy($bb.Scan0,$pb,0,$na)
  $a.UnlockBits($ba); $b.UnlockBits($bb)
  $n = 0; $mx = 0
  for ($i=0; $i -lt $na; $i+=4) {
    $d = [Math]::Abs($pa[$i]-$pb[$i]) + [Math]::Abs($pa[$i+1]-$pb[$i+1]) + [Math]::Abs($pa[$i+2]-$pb[$i+2])
    if ($d -gt $thr) { $n++; if ($d -gt $mx) { $mx = $d } }
  }
  return "changed=$n of $($wa*$ha) maxDelta=$mx"
}

$prev = $(Grab)
Write-Output "base ok=$($prev -ne $null)"

for ($round=1; $round -le 4; $round++) {
  Key 0x0D 0x28 400
  Start-Sleep -Seconds 7
  $cur = $(Grab)
  Write-Output ("round$round after-ENTER = " + (ImgDiff $prev $cur 18))
  $prev = $cur
}

$sb2 = New-Object System.Text.StringBuilder 512
[void][W]::GetWindowTextW($game,$sb2,512)
Write-Output ("caption AFTER = [" + $sb2.ToString() + "]")

$ow = 768; $oh = 432
$rc = New-Object System.Drawing.Rectangle(0,0,$ow,$oh)
$out = New-Object System.Drawing.Bitmap($ow,$oh)
$gg = [System.Drawing.Graphics]::FromImage($out)
$gg.InterpolationMode = 'HighQualityBicubic'
$gg.DrawImage($prev, $rc, 0, 0, $prev.Width, $prev.Height, [System.Drawing.GraphicsUnit]::Pixel)
$gg.Dispose()
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 90L)
$out.Save("C:\Users\akclark\ei14-out.jpg", $codec, $ep)
$out.Dispose()
Write-Output "saved ei14-out.jpg"
Write-Output "done"
