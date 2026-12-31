#!/bin/bash
echo "=== A. windows processes (vodka / game) ==="
powershell.exe -NoProfile -Command "Get-Process | Where-Object { \$_.ProcessName -match 'vodka|game_scarlett|larp|Vodka' } | Select-Object Id,ProcessName,StartTime,WorkingSet64,MainWindowTitle | Format-Table -AutoSize | Out-String -Width 300" 2>&1

echo
echo "=== B. screenshot ==="
powershell.exe -NoProfile -Command "
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
\$b = [System.Windows.Forms.SystemInformation]::VirtualScreen
\$bmp = New-Object System.Drawing.Bitmap \$b.Width, \$b.Height
\$g = [System.Drawing.Graphics]::FromImage(\$bmp)
\$g.CopyFromScreen(\$b.Left, \$b.Top, 0, 0, \$bmp.Size)
\$bmp.Save('C:\Users\akclark\screen.png')
\$g.Dispose(); \$bmp.Dispose()
Write-Output ('saved ' + \$b.Width + 'x' + \$b.Height)
" 2>&1

echo
echo "=== C. foreground window title ==="
powershell.exe -NoProfile -Command "
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class W {
  [DllImport(\"user32.dll\")] public static extern IntPtr GetForegroundWindow();
  [DllImport(\"user32.dll\")] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport(\"user32.dll\")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
}
"@
\$h = [W]::GetForegroundWindow()
\$sb = New-Object System.Text.StringBuilder 512
[void][W]::GetWindowText(\$h, \$sb, 512)
\$pid2 = 0
[void][W]::GetWindowThreadProcessId(\$h, [ref]\$pid2)
Write-Output ('hwnd=' + \$h + ' title=' + \$sb.ToString() + ' pid=' + \$pid2)
" 2>&1

echo
echo "=== D. launcher.log tail (last 40 lines) + size/mtime ==="
ls -l --time-style=full-iso "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/logs/launcher.log" 2>&1
tail -40 "/mnt/c/Users/akclark/AppData/Roaming/app.skuza.vodka/logs/launcher.log" 2>&1
echo
echo "=== E. current time ==="
date -u; date