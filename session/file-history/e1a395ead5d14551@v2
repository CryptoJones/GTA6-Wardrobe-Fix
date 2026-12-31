$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class W {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", EntryPoint="GetWindowThreadProcessId")] public static extern uint GWTPID(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool at);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Rt,B; }
}
"@
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
}
public class SI2 {
  [StructLayout(LayoutKind.Sequential)] public struct MI { public int x; public int y; public uint mouseData; public uint flags; public uint time; public UIntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT2 { public uint type; public uint pad; public MI mi; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT2[] a, int cb);
}
"@
$script:target = (Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1).Id
if (-not $script:target) { "no vodka"; exit }
$script:out = New-Object System.Collections.ArrayList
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

function Cap($h) {
  $s = New-Object System.Text.StringBuilder 512
  [W]::GetWindowTextW($h, $s, 512) | Out-Null
  return $s.ToString() }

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

function ImgDiff($a, $b, $thr) {
  $w = [Math]::Min($a.Width,$b.Width); $ht = [Math]::Min($a.Height,$b.Height)
  $rect = New-Object System.Drawing.Rectangle 0,0,$w,$ht
  $fa = $a.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $fb = $b.LockBits($rect, [System.Drawing.Imaging.ImageLockMode]::ReadOnly, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $na = $w*$ht*4
  $ba = New-Object byte[] $na; $bb = New-Object byte[] $na
  [System.Runtime.InteropServices.Marshal]::Copy($fa.Scan0,$ba,0,$na)
  [System.Runtime.InteropServices.Marshal]::Copy($fb.Scan0,$bb,0,$na)
  $a.UnlockBits($fa); $b.UnlockBits($fb)
  $n = 0; $maxd = 0; $minx=99999; $miny=99999; $maxx=-1; $maxy=-1
  for ($i=0; $i -lt $na; $i+=4) {
    $d = [Math]::Abs($ba[$i]-$bb[$i])
    $d2 = [Math]::Abs($ba[$i+1]-$bb[$i+1])
    if ($d2 -gt $d) { $d = $d2 }
    $d3 = [Math]::Abs($ba[$i+2]-$bb[$i+2])
    if ($d3 -gt $d) { $d = $d3 }
    if ($d -gt $thr) {
      $n++
      if ($d -gt $maxd) { $maxd = $d }
      $px = [int]($i/4) % $w; $py = [int]($i/4) / $w
      if ($px -lt $minx) { $minx = $px }; if ($py -lt $miny) { $miny = $py }
      if ($px -gt $maxx) { $maxx = $px }; if ($py -gt $maxy) { $maxy = $py }
    } }
  if ($maxx -lt 0) { return "changed=0 of $($w*$ht)" }
  return "changed=$n of $($w*$ht)  maxDelta=$maxd  bbox=($minx,$miny)-($maxx,$maxy)"
}

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class SK {
  [StructLayout(LayoutKind.Sequential)] public struct KI { public ushort vk; public ushort scan; public uint flags; public uint time; public UIntPtr extra; public UIntPtr z; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUTK { public uint type; public uint pad; public KI ki; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUTK[] a, int cb);
}
"@

function Key($vk, $scan, $ms) {
  $d = New-Object SK+INPUTK
  $d.type = 1; $d.ki.vk = $vk; $d.ki.scan = $scan; $d.ki.flags = 0
  $u = New-Object SK+INPUTK
  $u.type = 1; $u.ki.vk = $vk; $u.ki.scan = $scan; $u.ki.flags = 2
  [SK]::SendInput(1, @($d), 40) | Out-Null
  Start-Sleep -Milliseconds $ms
  [SK]::SendInput(1, @($u), 40) | Out-Null
}

function Click($h) {
  $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
  $cx = [int](($r.L + $r.Rt)/2); $cy = [int](($r.T + $r.B)/2)
  $d = New-Object SI2+INPUT2
  $d.type = 0; $d.mi.x = $cx; $d.mi.y = $cy; $d.mi.flags = 2
  $up = New-Object SI2+INPUT2
  $up.type = 0; $up.mi.x = $cx; $up.mi.y = $cy; $up.mi.flags = 4
  [SI2]::SendInput(1, @($d), 40) | Out-Null
  Start-Sleep -Milliseconds 60
  [SI2]::SendInput(1, @($up), 40) | Out-Null
  return "$cx,$cy"
}

"caption BEFORE = [" + (Cap $h) + "]"
"fg=" + (Force $h)
$pr = Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1
$cpu0 = $pr.TotalProcessorTime

$b = $(Grab)
"base ok=$($b.Ok)"

Key 0x0D 0x1C 400
Start-Sleep -Seconds 8
$c1 = $(Grab)
"d1 (base->+8s after ENTER) = " + (ImgDiff $b.Bmp $c1.Bmp 6)

Start-Sleep -Seconds 8
$c2 = $(Grab)
"d2 (c1->+8s) = " + (ImgDiff $c1.Bmp $c2.Bmp 6)

Click $h
Start-Sleep -Seconds 6
$c3 = $(Grab)
"d3 (c2->+6s after CLICK) = " + (ImgDiff $c2.Bmp $c3.Bmp 6)

Key 0x70 0x3B 400
Start-Sleep -Seconds 8
$c4 = $(Grab)
"d4 (c3->+8s after F) = " + (ImgDiff $c3.Bmp $c4.Bmp 6)

Start-Sleep -Seconds 8
$c5 = $(Grab)
"d5 (c4->+8s) = " + (ImgDiff $c4.Bmp $c5.Bmp 6)

"caption AFTER  = [" + (Cap $h) + "]"
$pr = Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1
"cpu delta = " + [math]::Round((($pr.TotalProcessorTime) - $cpu0).TotalSeconds,2) + " s"

$c5.Bmp.Save('C:\Users\akclark\ei13-final.png')
$b.Bmp.Save('C:\Users\akclark\ei13-base.png')
"done"