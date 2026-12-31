$ErrorActionPreference = 'Continue'

Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Windows.Forms

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
using System.Text;
using System.Drawing;

public class W {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)]
  public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)]
  public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")]
  public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")]
  public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")]
  public static extern IntPtr GetForegroundWindow();
  [DllImport("kernel32.dll")]
  public static extern int GetCurrentThreadId();
  [DllImport("user32.dll")]
  public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")]
  public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")]
  public static extern bool SetForegroundWindow(IntPtr h);
  public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
}

public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")]
  public static extern bool EnumWindows(EnumProc p, IntPtr l);
}

public class SK {
  [StructLayout(LayoutKind.Sequential)]
  public struct KI { public ushort vk; public ushort scan; public uint flags; public uint time; public uint extra; }
  [StructLayout(LayoutKind.Sequential)]
  public struct INPUTK { public uint type; public uint pad; public KI ki; public uint p2; public uint p3; public uint p4; public uint p5; }
  [DllImport("user32.dll")]
  public static extern uint SendInput(uint n, INPUTK[] a, int size);
}
"@

function Find-Game {
  $found = New-Object System.Collections.ArrayList
  $cb = [CB+EnumProc] {
    param($h, $l)
    $sb = New-Object System.Text.StringBuilder 256
    [void][W]::GetClassNameW($h, $sb, 256)
    if ($sb.ToString() -eq 'sgaWindowClass') {
      $r = New-Object 'W+RECT'
      [void][W]::GetWindowRect($h, [ref]$r)
      $w = $r.Right - $r.Left
      $ht = $r.Bottom - $r.Top
      $p = 0
      [void][W]::GetWindowThreadProcessId($h, [ref]$p)
      [void]$found.Add(@{ h = $h; area = ($w * $ht); w = $w; ht = $ht; pid = $p })
    }
    return $true
  }
  [void][CB]::EnumWindows($cb, [IntPtr]::Zero)
  $best = $null
  foreach ($f in $found) { if ($null -eq $best -or $f.area -gt $best.area) { $best = $f } }
  return $best
}

function Cap($h) {
  $r = New-Object 'W+RECT'
  [void][W]::GetWindowRect($h, [ref]$r)
  $w = $r.Right - $r.Left
  $ht = $r.Bottom - $r.Top
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hc = $g.GetHdc()
  $ok = [W]::PrintWindow($h, $hc, 2)
  $g.ReleaseHdc($hc)
  $g.Dispose()
  return @{ bmp = $bmp; ok = $ok; w = $w; ht = $ht }
}

function CapText($h) {
  $sb = New-Object System.Text.StringBuilder 512
  [void][W]::GetWindowTextW($h, $sb, 512)
  return $sb.ToString()
}

function ImgDiff($a, $b, $thr) {
  $wa = $a.w; $ha = $a.ht
  $wb = $b.w; $hb = $b.ht
  if ($wa -ne $wb -or $ha -ne $hb) { return "SIZE MISMATCH ${wa}x${ha} vs ${wb}x${hb}" }
  $n = $wa * $ha
  $ra = New-Object System.Drawing.Rectangle(0, 0, $wa, $ha)
  $rb = New-Object System.Drawing.Rectangle(0, 0, $wb, $hb)
  $ro = [System.Drawing.Imaging.ImageLockMode]::ReadOnly
  $pf = [System.Drawing.Imaging.PixelFormat]::Format32bppArgb
  $ia = New-Object 'int[]' $n
  $ib = New-Object 'int[]' $n
  $ba = $a.bmp.LockBits($ra, $ro, $pf)
  $bb = $b.bmp.LockBits($rb, $ro, $pf)
  [System.Runtime.InteropServices.Marshal]::Copy($ba.Scan0, $ia, 0, $n)
  [System.Runtime.InteropServices.Marshal]::Copy($bb.Scan0, $ib, 0, $n)
  $a.bmp.UnlockBits($ba)
  $b.bmp.UnlockBits($bb)
  $changed = 0
  $maxd = 0
  $minx = 999999; $miny = 999999; $maxx = -1; $maxy = -1
  for ($i = 0; $i -lt $n; $i++) {
    $pa = $ia[$i]; $pb = $ib[$i]
    $dr = [Math]::Abs((($pa -shr 16) -band 255) - (($pb -shr 16) -band 255))
    $dg = [Math]::Abs((($pa -shr 8) -band 255) - (($pb -shr 8) -band 255))
    $db = [Math]::Abs(($pa -band 255) - ($pb -band 255))
    $d = $dr + $dg + $db
    if ($d -gt $thr) {
      $changed++
      if ($d -gt $maxd) { $maxd = $d }
      $x = $i % $wa
      $y = [Math]::Floor($i / $wa)
      if ($x -lt $minx) { $minx = $x }
      if ($y -lt $miny) { $miny = $y }
      if ($x -gt $maxx) { $maxx = $x }
      if ($y -gt $maxy) { $maxy = $y }
    }
  }
  if ($maxx -lt 0) {
    return "changed=0 of $n maxDelta=$maxd bbox=none"
  }
  return "changed=$changed of $n maxDelta=$maxd bbox=($minx,$miny)-($maxx,$maxy)"
}

function Key($vk, $scan, $ms) {
  $d = New-Object 'SK+INPUTK'
  $d.type = 1
  $d.ki.vk = [ushort]$vk
  $d.ki.scan = [ushort]$scan
  $u = New-Object 'SK+INPUTK'
  $u.type = 2
  $u.ki.vk = [ushort]$vk
  $u.ki.scan = [ushort]$scan
  $u.ki.flags = 2
  $arr = @($d, $u)
  $sz = [System.Runtime.InteropServices.Marshal]::SizeOf($d)
  [void][SK]::SendInput(2, $arr, $sz)
  Start-Sleep -Milliseconds $ms
}

$g = Find-Game
if ($null -eq $g) { Write-Output 'NO GAME WINDOW'; exit }
$h = $g.h
Write-Output ("pid={0} game={1} win={2}x{3}" -f $g.pid, $h.ToInt64(), $g.w, $g.ht)
Write-Output ("caption BEFORE = [{0}]" -f (CapText $h))

$fg = [W]::GetForegroundWindow()
$tidF = [System.Diagnostics.Process]::GetCurrentProcess().Id
$tidG = 0
[void][W]::GetWindowThreadProcessId($h, [ref]$tidG)
$myTid = [W]::GetCurrentThreadId()
[void][W]::AttachThreadInput($myTid, $tidG, $true)
[void][W]::SetForegroundWindow($h)
[void][W]::AttachThreadInput($myTid, $tidG, $false)
$fg2 = [W]::GetForegroundWindow()
Write-Output ("fg={0}" -f ($fg2 -eq $h))

$base = Cap $h
Write-Output ("base ok={0}" -f $base.ok)

for ($r = 1; $r -le 5; $r++) {
  Start-Sleep -Seconds 20
  $c = Cap $h
  Write-Output ("round$r (+20s, t=+" + (20 * $r) + "s from task start) = " + (ImgDiff $base $c 40))
  $base = $c
}

Write-Output ("caption AFTER  = [{0}]" -f (CapText $h))

$out = 'C:\Users\akclark\scrp-out.jpg'
$bmp = $base.bmp
$ow = 768
$oh = 432
$sz = New-Object System.Drawing.Size($ow, $oh)
$small = New-Object System.Drawing.Bitmap($bmp, $sz)
$jpg = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
  Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
  [System.Drawing.Imaging.Encoder]::Quality, [long]88)
$small.Save($out, $jpg, $ep)
Write-Output "saved $out"

$fout = 'C:\Users\akclark\scrp-full.jpg'
$ep2 = New-Object System.Drawing.Imaging.EncoderParameters 1
$ep2.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter(
  [System.Drawing.Imaging.Encoder]::Quality, [long]92)
$bmp.Save($fout, $jpg, $ep2)
Write-Output "saved $fout"