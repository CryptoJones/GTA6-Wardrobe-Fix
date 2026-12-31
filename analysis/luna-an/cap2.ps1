Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Runtime.InteropServices;
using System.Collections.Generic;
public class E2 {
  public delegate bool Ed(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(Ed f, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetClassNameW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  public static List<string> Lines = new List<string>();
  public static List<IntPtr> Found = new List<IntPtr>();
  public static void Run() {
    Ed d = delegate(IntPtr h, IntPtr l) {
      StringBuilder cn = new StringBuilder(256);
      GetClassNameW(h, cn, 256);
      StringBuilder tt = new StringBuilder(256);
      GetWindowTextW(h, tt, 256);
      RECT r; GetWindowRect(h, out r);
      uint pid; GetWindowThreadProcessId(h, out pid);
      string line = string.Format("hwnd={0} pid={1} vis={2} rect={3}x{4} cls={5} txt={6}",
        h.ToInt64(), pid, IsWindowVisible(h), r.R-r.L, r.B-r.T, cn.ToString(), tt.ToString());
      Lines.Add(line);
      if (cn.ToString() == "sgaWindowClass") Found.Add(h);
      return true;
    };
    EnumWindows(d, IntPtr.Zero);
  }
}
'@
[E2]::Run()
Write-Output ("TOTAL-TOPLEVEL=" + [E2]::Lines.Count)
Write-Output "=== vodka processes ==="
Get-Process -Name vodka -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ("pid={0} ws={1} title={2}" -f $_.Id, $_.WorkingSet64, $_.MainWindowTitle) }
Write-Output "=== windows of vodka pids ==="
$pids = @(Get-Process -Name vodka -ErrorAction SilentlyContinue | ForEach-Object { $_.Id })
foreach ($l in [E2]::Lines) { if ($l -match "pid=($($pids -join '|'))\b") { Write-Output $l } }
Write-Output "=== sgaWindowClass hits ==="
foreach ($f in [E2]::Found) { Write-Output ("FOUND {0}" -f $f.ToInt64()) }
Write-Output "=== all non-empty-title windows ==="
foreach ($l in [E2]::Lines) { if ($l -notmatch 'txt=$') { Write-Output $l } }
