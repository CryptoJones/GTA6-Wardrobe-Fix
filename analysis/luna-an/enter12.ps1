$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", EntryPoint="GetWindowThreadProcessId")] public static extern uint GWTPID(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool at);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Rt,B; }
}
"@
$cb = { param($h,$l)
  $c = New-Object System.Text.StringBuilder 512
  [W]::GetClassNameW($h, $c, 512) | Out-Null
  $p = 0; [W]::GWTPID($h, [ref]$p) | Out-Null
  if ($p -eq $script:target) {
    $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
    [void]$script:out.Add([pscustomobject]@{H=$h;Cls=$c.ToString();Area=($r.Rt-$r.L)*($r.B-$r.T)}) }
  return $true }

$script:target = (Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1).Id
if (-not $script:target) { "no vodka"; exit }
$script:out = New-Object System.Collections.ArrayList
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
}
"@
$del = [CB+EnumProc]{ param($h,$l)
  $c = New-Object System.Text.StringBuilder 512
  [W]::GetClassNameW($h, $c, 512) | Out-Null
  $p = 0; [W]::GWTPID($h, [ref]$p) | Out-Null
  if ($p -eq $script:target) {
    $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
    [void]$script:out.Add([pscustomobject]@{H=$h;Cls=$c.ToString();Area=($r.Rt-$r.L)*($r.B-$r.T)}) }
  return $true }
[CB]::EnumWindows($del, [IntPtr]::Zero) | Out-Null
$game = $script:out | Where-Object { $_.Cls -eq 'sgaWindowClass' } | Sort-Object Area -Descending | Select -First 1
if (-not $game) { "no game window"; exit }
$h = $game.H
"pid=$($script:target) game=$h"

function Force($h) {
  $fg = [W]::GetForegroundWindow()
  $pf = 0; $pt = 0
  $tidF = [W]::GWTPID($fg, [ref]$pf)
  $tidT = [W]::GWTPID($h, [ref]$pt)
  $me = [W]::GetCurrentThreadId()
  [W]::AttachThreadInput($me, $tidT, $true) | Out-Null
  [W]::AttachThreadInput($tidF, $tidT, $true) | Out-Null
  [W]::SetForegroundWindow($h) | Out-Null
  Start-Sleep -Milliseconds 250
  [W]::AttachThreadInput($me, $tidT, $false) | Out-Null
  return ([W]::GetForegroundWindow() -eq $h)
}

function Grab() {
  $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
  $w = $r.Rt - $r.L; $ht = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  $ok = [W]::PrintWindow($h, $hdc, 2)
  $g.ReleaseHdc($hdc); $g.Dispose()
  return @{Ok=$ok; Bmp=$bmp; W=$w; H=$ht}
}

# --- diff two bitmaps: report changed-pixel count, max delta, bbox of changes ---
function ImgDiff($a, $b) {
  $w = [Math]::Min($a.Width, $b.Width); $ht = [Math]::Min($a.Height, $b.Height)
  $n = 0; $maxd = 0; $minx = 99999; $miny = 99999; $maxx = -1; $maxy = -1
  for ($y=0; $y -lt $ht; $y+=2) { for ($x=0; $x -lt $w; $x+=2) {
    $ca = $a.GetPixel($x,$y); $cb2 = $b.GetPixel($x,$y)
    $d = [Math]::Max([Math]::Max([Math]::Abs($ca.R-$cb2.R),[Math]::Abs($ca.G-$cb2.G)),[Math]::Abs($ca.B-$cb2.B))
    if ($d -gt 12) {
      $n++
      if ($d -gt $maxd) { $maxd = $d }
      if ($x -lt $minx) { $minx = $x }; if ($y -lt $miny) { $miny = $y }
      if ($x -gt $maxx) { $maxx = $x }; if ($y -gt $maxy) { $maxy = $y }
    } } }
  $tot = ([int](($w/2)+1)) * ([int](($ht/2)+1))
  if ($maxx -lt 0) { return "changed=0 of $tot" }
  return "changed=$n of $tot  maxDelta=$maxd  bbox=($minx,$miny)-($maxx,$maxy)"
}

function Key($vk, $scan, $ms) {
  Add-Type @"
using System;
using System.Runtime.InteropServices;
public class SI {
  [StructLayout(LayoutKind.Sequential)] public struct KI { public ushort vk; public ushort scan; public uint flags; public uint time; public UIntPtr extra; public UIntPtr z; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public uint pad; public KI ki; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT[] a, int cb);
}
"@ -ErrorAction SilentlyContinue
  $i = New-Object SI+INPUT
  $i.type = 1; $i.ki.vk = $vk; $i.ki.scan = $scan; $i.ki.flags = 0
  $u = New-Object SI+INPUT
  $u.type = 1; $u.ki.vk = $vk; $u.ki.scan = $scan; $u.ki.flags = 2
  [SI]::SendInput(1, @($i), 40) | Out-Null
  Start-Sleep -Milliseconds $ms
  [SI]::SendInput(1, @($u), 40) | Out-Null
}

$pr = Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1
$cpu0 = $pr.TotalProcessorTime

"fg=" + (Force $h)
$c1 = $(Grab); "c1 ok=$($c1.Ok)"
Start-Sleep -Milliseconds 1500
$c2 = $(Grab); "c2 ok=$($c2.Ok)"
"CONTROL diff(c1,c2) = " + (ImgDiff $c1.Bmp $c2.Bmp)

Key 0x0D 0x1C 400
Start-Sleep -Seconds 4
$c3 = $(Grab); "c3 ok=$($c3.Ok)"
"TREATMENT diff(c2,c3) = " + (ImgDiff $c2.Bmp $c3.Bmp)

Start-Sleep -Seconds 3
$c4 = $(Grab)
"CONTROL2 diff(c3,c4) = " + (ImgDiff $c3.Bmp $c4.Bmp)

$c3.Bmp.Save('C:\Users\akclark\ei12-c3.png')
$c4.Bmp.Save('C:\Users\akclark\ei12-c4.png')

$pr = Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1
$cpu1 = $pr.TotalProcessorTime
"cpu delta over run = " + [math]::Round(($cpu1 - $cpu0).TotalSeconds,2) + " s of wall"
"done"