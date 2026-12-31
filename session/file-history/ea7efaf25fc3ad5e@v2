$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class W {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Rt,B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll", EntryPoint="GetWindowThreadProcessId")] public static extern uint GWTPID(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool at);
  [DllImport("user32.dll")] public static extern IntPtr GetLastActivePopup(IntPtr h);
  [DllImport("user32.dll")] public static extern bool EnumChildWindows(IntPtr h, EnumProc p, IntPtr l);
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [StructLayout(LayoutKind.Sequential)] public struct KI { public ushort vk; public ushort scan; public uint flags; public uint time; public UIntPtr extra; public UIntPtr z; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public uint pad; public KI ki; }
  [DllImport("user32.dll")] public static extern uint SendInput(uint n, INPUT[] a, int cb);
}
public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
}
'@
function Shot($tag) {
  $r = New-Object W+R
  [W]::GetWindowRect($game.H, [ref]$r) | Out-Null
  $w = $r.Rt - $r.L; $ht = $r.B - $r.T
  $bmp = New-Object System.Drawing.Bitmap $w, $ht
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $hdc = $g.GetHdc()
  $ok = [W]::PrintWindow($game.H, $hdc, 2)
  $g.ReleaseHdc($hdc); $g.Dispose()
  $f = "C:\Users\akclark\ei11-$tag.jpg"
  $bmp.Save($f, [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $sum = 0L; $n = 0
  for ($y=0; $y -lt $bmp.Height; $y+=12) { for ($x=0; $x -lt $bmp.Width; $x+=12) {
    $c = $bmp.GetPixel($x,$y); $sum += [int](($c.R+$c.G+$c.B)/3); $n++ } }
  $bmp.Dispose()
  "$tag ok=$ok meanLum=$([math]::Round($sum/[math]::Max(1,$n),2)) bytes=$((Get-Item $f).Length)"
}
function Kids {
  $n = 0
  $cb = [W+EnumProc]{ param($h,$l) $script:n++ ; return $true }
  $script:n = 0
  [W]::EnumChildWindows($game.H, $cb, [IntPtr]::Zero) | Out-Null
  return $script:n
}
function Key($vk, $scan, $ms) {
  $i = New-Object W+INPUT
  $i.type = 1; $i.ki.vk = $vk; $i.ki.scan = $scan; $i.ki.flags = 0
  $u = New-Object W+INPUT
  $u.type = 1; $u.ki.vk = $vk; $u.ki.scan = $scan; $u.ki.flags = 2
  $sz = 40
  [W]::SendInput(1, @($i), $sz) | Out-Null
  Start-Sleep -Milliseconds $ms
  [W]::SendInput(1, @($u), $sz) | Out-Null
}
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
$out = New-Object System.Collections.ArrayList
$cb = [CB+EnumProc]{ param($h,$l)
  $c = New-Object System.Text.StringBuilder 512
  [W]::GetClassNameW($h, $c, 512) | Out-Null
  $p = 0; [W]::GWTPID($h, [ref]$p) | Out-Null
  if ($p -eq $target) {
    $r = New-Object W+R; [W]::GetWindowRect($h, [ref]$r) | Out-Null
    [void]$out.Add([pscustomobject]@{H=$h;Cls=$c.ToString();Area=($r.Rt-$r.L)*($r.B-$r.T)}) }
  return $true }
$target = (Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1).Id
if (-not $target) { "no vodka"; exit }
[CB]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
$game = $out | Where-Object { $_.Cls -eq 'sgaWindowClass' } | Sort-Object Area -Descending | Select -First 1
"pid=$target game=$($game.H)"
"input struct size = $(40)"
"children before = $(Kids)"
Shot 'base'
Start-Sleep -Milliseconds 1200
Shot 'base2'
$fg = Force $game.H
"foreground=$fg"
Key 0x0D 0x1C 400
Start-Sleep -Seconds 4
"children after-enter = $(Kids)"
Shot 'enter'
Start-Sleep -Seconds 3
Shot 'enter2'
"done"
