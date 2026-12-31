Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public class Win {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)]
  public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")]
  public static extern bool PrintWindow(IntPtr h, IntPtr hdc, uint flags);
  [DllImport("user32.dll")]
  public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")]
  public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
}
'@

$h = [IntPtr]::Zero
Get-Process -Name vodka -ErrorAction SilentlyContinue | ForEach-Object {
  $_.MainWindowHandle
} | Where-Object { $_ -ne [IntPtr]::Zero } | ForEach-Object {
  $sb = New-Object System.Text.StringBuilder 256
  [void][Win]::GetClassNameW($_, $sb, 256)
  Write-Output ("cand hwnd={0} class={1}" -f $_.ToInt64(), $sb.ToString())
  if ($sb.ToString() -eq "sgaWindowClass") { if ($h -eq [IntPtr]::Zero) { $h = $_ } }
}

if ($h -eq [IntPtr]::Zero) {
  # fall back: scan all top-level windows
  Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public class Enum2 {
  public delegate bool E(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(E f, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  public static System.Collections.Generic.List<IntPtr> Found = new System.Collections.Generic.List<IntPtr>();
  public static void Run() {
    E d = delegate(IntPtr h, IntPtr l) {
      StringBuilder sb = new StringBuilder(256);
      GetClassNameW(h, sb, 256);
      if (sb.ToString() == "sgaWindowClass") Found.Add(h);
      return true;
    };
    EnumWindows(d, IntPtr.Zero);
  }
}
'@
  [Enum2]::Run()
  foreach ($c in [Enum2]::Found) { Write-Output ("enum hwnd={0}" -f $c.ToInt64()); if ($h -eq [IntPtr]::Zero) { $h = $c } }
}

if ($h -eq [IntPtr]::Zero) { Write-Output "NO-WINDOW"; exit }

$r = New-Object Win+RECT
[void][Win]::GetClientRect($h, [ref]$r)
$w = $r.R - $r.L; $ht = $r.B - $r.T
Write-Output ("hwnd={0} client={1}x{2}" -f $h.ToInt64(), $w, $ht)

$bmp = New-Object System.Drawing.Bitmap($w, $ht)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$hdc = $g.GetHdc()
$ok = [Win]::PrintWindow($h, $hdc, 2)
$g.ReleaseHdc($hdc)
$g.Dispose()
Write-Output ("PrintWindow ok={0}" -f $ok)

$ic = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq "image/jpeg" }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]92)
$dst = "C:\Users\akclark\cap1.jpg"
if (Test-Path $dst) { Remove-Item $dst -Force }
$bmp.Save($dst, $ic, $ep)
$bmp.Dispose()
Write-Output ("SAVED {0} {1} bytes" -f $dst, (Get-Item $dst).Length)
