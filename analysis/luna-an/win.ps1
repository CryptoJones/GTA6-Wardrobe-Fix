Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
public class Win32 {
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr l);
  [DllImport("user32.dll")] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern int GetWindowTextLengthW(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern int GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
}
'@

function SafeTitle([IntPtr]$h) {
  try {
    $n = [Win32]::GetWindowTextLengthW($h)
    if ($n -le 0 -or $n -gt 4096) { return "" }
    $sb = New-Object System.Text.StringBuilder ($n + 2)
    [void][Win32]::GetWindowTextW($h, $sb, $sb.Capacity)
    return $sb.ToString()
  } catch { return "<title fault>" }
}

$v = Get-Process vodka -ErrorAction SilentlyContinue

Write-Output "=== C vodka.exe processes ==="
if (-not $v) { Write-Output "no vodka.exe process" }
else { $v | ForEach-Object { Write-Output ("pid={0} hwnd={1} title='{2}' ws={3:N0}K" -f $_.Id, $_.MainWindowHandle, $_.MainWindowTitle, ($_.WorkingSet64/1KB)) } }

Write-Output ""
Write-Output "=== D windows owned by vodka.exe ==="
if ($v) {
  $pids = @($v | ForEach-Object { $_.Id })
  $hit = 0
  $cb = [Win32+EnumProc]{
    param($h, $l)
    try {
      $p = 0
      [void][Win32]::GetWindowThreadProcessId($h, [ref]$p)
      if ($pids -contains $p) {
        $r = New-Object Win32+RECT
        [void][Win32]::GetWindowRect($h, [ref]$r)
        Write-Output ("hwnd={0} vis={1} min={2} rect={3},{4} {5}x{6} title='{7}'" -f `
          $h, [Win32]::IsWindowVisible($h), [Win32]::IsIconic($h), $r.Left, $r.Top, `
          ($r.Right - $r.Left), ($r.Bottom - $r.Top), (SafeTitle $h))
        $script:hit = $script:hit + 1
        if ($script:first -eq $null) {
          $script:first = $h
          [void][Win32]::ShowWindow($h, 9)
          [void][Win32]::SetForegroundWindow($h)
          Write-Output "  -> restored + foregrounded"
        }
      }
    } catch { Write-Output ("  (fault on hwnd={0})" -f $h) }
    return $true
  }
  [void][Win32]::EnumWindows($cb, [IntPtr]::Zero)
  if ($hit -eq 0) { Write-Output "vodka.exe owns NO top-level window" }
}

Write-Output ""
Write-Output "=== B processes with a main window handle ==="
Get-Process | Where-Object { $_.MainWindowHandle -ne 0 } |
  ForEach-Object { Write-Output ("{0,-7} {1,-28} hwnd={2,-10} {3}" -f $_.Id, $_.ProcessName, $_.MainWindowHandle, $_.MainWindowTitle) }

Write-Output ""
Write-Output "=== A every top-level window ==="
$rows = New-Object System.Collections.ArrayList
$cb2 = [Win32+EnumProc]{
  param($h, $l)
  try {
    $t = SafeTitle $h
    $p = 0
    [void][Win32]::GetWindowThreadProcessId($h, [ref]$p)
    $r = New-Object Win32+RECT
    [void][Win32]::GetWindowRect($h, [ref]$r)
    if ($t.Length -gt 0 -or [Win32]::IsWindowVisible($h)) {
      [void]$rows.Add(("{0,-7} vis={1,-5} min={2,-5} {3},{4} {5}x{6}  {7}" -f `
        $p, [Win32]::IsWindowVisible($h), [Win32]::IsIconic($h), $r.Left, $r.Top, `
        ($r.Right - $r.Left), ($r.Bottom - $r.Top), $t))
    }
  } catch { [void]$rows.Add("(fault)") }
  return $true
}
[void][Win32]::EnumWindows($cb2, [IntPtr]::Zero)
$rows | ForEach-Object { Write-Output $_ }

Start-Sleep -Seconds 2

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$b = [System.Windows.Forms.SystemInformation]::VirtualScreen
$bmp = New-Object System.Drawing.Bitmap $b.Width, $b.Height
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($b.Left, $b.Top, 0, 0, $bmp.Size)
$g.Dispose()
$out = "C:\Users\akclark\shot.png"
if (Test-Path $out) { Remove-Item $out -Force }
$bmp.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
Write-Output ""
Write-Output ("=== E captured {0}x{1} -> {2} ({3} bytes)" -f $b.Width, $b.Height, $out, (Get-Item $out).Length)