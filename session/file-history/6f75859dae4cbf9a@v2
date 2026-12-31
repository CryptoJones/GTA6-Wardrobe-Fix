#!/bin/bash
# p40: where is the vodka window, and what does the title "Americas" mean?
R=/mnt/c/Users/akclark/source/repos/git.vodka.build

echo "=== A the vodka window rect (no enumeration) ==="
cat > /mnt/c/Users/akclark/rect.ps1 <<'PS'
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class W2 {
  [DllImport("user32.dll")] public static extern int GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
}
'@
$p = Get-Process vodka -ErrorAction SilentlyContinue
if (-not $p) { Write-Output "no vodka.exe"; exit }
$h = [IntPtr]$p.MainWindowHandle
Write-Output ("hwnd={0} visible={1} minimized={2}" -f $h, [W2]::IsWindowVisible($h), [W2]::IsIconic($h))
$r = New-Object W2+RECT
[void][W2]::GetWindowRect($h, [ref]$r)
Write-Output ("rect left={0} top={1} right={2} bottom={3}  => {4}x{5}" -f `
  $r.L, $r.T, $r.R, $r.B, ($r.R - $r.L), ($r.B - $r.T))
Write-Output "screen: $([System.Windows.Forms.SystemInformation]::VirtualScreen)"
[void][W2]::ShowWindow($h, 9)
[void][W2]::SetForegroundWindow($h)
Write-Output "foregrounded"
PS
cmd.exe /c 'powershell -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\rect.ps1' 2>&1 | head -20

echo ""
echo "=== B what builds the window title (search for 'VODKA ' + fps) ==="
grep -rn --include=*.rs -E 'draws/frame|ms/frame|set_title|window_title|SetWindowText' "$R/launcher" "$R/crates" "$R/apps" 2>/dev/null | head -30

echo ""
echo "=== C where does the word Americas come from in the repo ==="
grep -rn --include=*.rs -i 'americas' "$R/launcher" "$R/crates" "$R/apps" 2>/dev/null | head -20
grep -rani 'americas' /mnt/c/gta6-staging/Game/MicrosoftGame.Config /mnt/c/gta6-staging/Game/appxmanifest.xml 2>/dev/null | head -10

echo ""
echo "=== D recent non-hint lines from the live run log ==="
L=/mnt/c/Users/akclark/p36-run.log
echo "log bytes: $(wc -c < "$L")"
grep -a -v 'connectivity hint' "$L" | tail -25 | sed 's/\x1b\[[0-9;]*m//g'

echo ""
echo "=== E scene / screen / menu names in the log ==="
grep -a -oiE '(scene|screen|menu|loading|splash|title screen|main menu)[^,]{0,60}' "$L" 2>/dev/null | sort | uniq -c | sort -rn | head -20

echo ""
echo "=== F sockets for vodka now ==="
cmd.exe /c 'netstat -ano' 2>/dev/null | tr -d '\r' | awk '$5==34148 || $NF==34148' | head -20
echo "count: $(cmd.exe /c 'netstat -ano' 2>/dev/null | tr -d '\r' | grep -c 34148)"