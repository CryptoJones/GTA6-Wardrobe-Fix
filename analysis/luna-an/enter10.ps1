$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class W {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Rt,B; }
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
}
public class CB {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc p, IntPtr l);
}
'@
function Info($h) {
  $t = New-Object System.Text.StringBuilder 512
  [W]::GetWindowTextW($h, $t, 512) | Out-Null
  $c = New-Object System.Text.StringBuilder 512
  [W]::GetClassNameW($h, $c, 512) | Out-Null
  $r = New-Object W+R
  [W]::GetWindowRect($h, [ref]$r) | Out-Null
  $p = 0; [W]::GetWindowThreadProcessId($h, [ref]$p) | Out-Null
  [pscustomobject]@{ H=$h; Txt=$t.ToString(); Cls=$c.ToString(); Pid=$p
    Area=($r.Rt-$r.L)*($r.B-$r.T); Vis=[W]::IsWindowVisible($h) }
}
$out = New-Object System.Collections.ArrayList
$cb = [CB+EnumProc]{ param($h,$l)
  $i = Info $h
  if ($i.Pid -eq $target) { [void]$out.Add($i) }
  return $true }
$target = (Get-Process vodka -ErrorAction SilentlyContinue | Select -First 1).Id
if (-not $target) { "no vodka"; exit }
"target pid=$target"
[CB]::EnumWindows($cb, [IntPtr]::Zero) | Out-Null
$game = $out | Where-Object { $_.Cls -eq 'sgaWindowClass' } | Sort-Object Area -Descending | Select -First 1
"game hwnd=$($game.H) area=$($game.Area)"
$r = New-Object W+R
[W]::GetWindowRect($game.H, [ref]$r) | Out-Null
$w = $r.Rt - $r.L; $ht = $r.B - $r.T
"rect=${w}x${ht}"

# --- method 1: CopyFromScreen (what enter8 used) ---
$bmp = New-Object System.Drawing.Bitmap $w, $ht
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($r.L, $r.T, 0, 0, $bmp.Size)
$g.Dispose()
$bmp.Save('C:\Users\akclark\pw-screen.png')
"screen copy saved $($w)x${ht}"

# --- method 2: PrintWindow PW_RENDERFULLCONTENT (0x2) ---
$bmp2 = New-Object System.Drawing.Bitmap $w, $ht
$g2 = [System.Drawing.Graphics]::FromImage($bmp2)
$hdc = $g2.GetHdc()
$ok = [W]::PrintWindow($game.H, $hdc, 2)
$g2.ReleaseHdc($hdc)
$g2.Dispose()
$bmp2.Save('C:\Users\akclark\pw-printwin.png')
"PrintWindow(2) ok=$ok saved"

# --- report mean luminance of each ---
foreach ($f in @('C:\Users\akclark\pw-screen.png','C:\Users\akclark\pw-printwin.png')) {
  $b = New-Object System.Drawing.Bitmap $f
  $sum = 0L; $n = 0
  for ($y=0; $y -lt $b.Height; $y+=16) { for ($x=0; $x -lt $b.Width; $x+=16) {
    $c = $b.GetPixel($x,$y); $sum += [int](($c.R+$c.G+$c.B)/3); $n++ } }
  $b.Dispose()
  "$([System.IO.Path]::GetFileName($f)) meanLum=$([math]::Round($sum/[math]::Max(1,$n),2)) samples=$n"
}
"done"
