$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Drawing

Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
using System.Text;

public struct RECT2 { public int left; public int top; public int right; public int bottom; }

public class W2 {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT2 r);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr l);
  public delegate bool EnumWindowsProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);

  public static string Title(IntPtr h) {
    if (h == IntPtr.Zero) return "<null>";
    System.Text.StringBuilder s = new System.Text.StringBuilder(512);
    GetWindowTextW(h, s, 512);
    return s.ToString();
  }
  public static string Cls(IntPtr h) {
    if (h == IntPtr.Zero) return "<null>";
    System.Text.StringBuilder s = new System.Text.StringBuilder(256);
    GetClassNameW(h, s, 256);
    return s.ToString();
  }
  public static string Rect(IntPtr h) {
    RECT2 r; GetWindowRect(h, out r);
    return string.Format("({0},{1})-({2},{3})", r.left, r.top, r.right, r.bottom);
  }
  public static uint Pid(IntPtr h) { uint p = 0; GetWindowThreadProcessId(h, out p); return p; }
}
'@

Write-Output "=== processes ==="
Get-Process vodka -ErrorAction SilentlyContinue | ForEach-Object {
  Write-Output ("  pid={0} ws={1}K title='{2}'" -f $_.Id, $_.WorkingSet64, $_.MainWindowTitle)
}

Write-Output "=== all visible top-level windows ==="
$cb = [W2+EnumWindowsProc]{
  param($h, $l)
  if ([W2]::IsWindowVisible($h)) {
    $c = [W2]::Cls($h)
    $t = [W2]::Title($h)
    $p = [W2]::Pid($h)
    Write-Output ("  hwnd={0} pid={1} cls='{2}' rect={3} iconic={4} title='{5}'" -f $h, $p, $c, [W2]::Rect($h), [W2]::IsIconic($h), $t)
  }
  return $true
}
[void][W2]::EnumWindows($cb, [IntPtr]::Zero)

$fg = [W2]::GetForegroundWindow()
Write-Output ("=== foreground hwnd={0} pid={1} cls='{2}' title='{3}' ===" -f $fg, [W2]::Pid($fg), [W2]::Cls($fg), [W2]::Title($fg))

Write-Output "=== log tail size ==="
$li = Get-Item C:\Users\akclark\p50-run.log
Write-Output ("  {0} bytes  mtime={1}" -f $li.Length, $li.LastWriteTime)