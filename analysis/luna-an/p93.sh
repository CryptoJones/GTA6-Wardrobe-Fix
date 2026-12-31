#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
C=/mnt/c/Users/akclark
S=/mnt/c/Windows/System32
ls -l $C/pw-*.png 2>&1 | clean
cat > /mnt/c/Users/akclark/dn.ps1 <<'PS'
Add-Type -AssemblyName System.Drawing
foreach ($n in @('pw-screen','pw-printwin')) {
  $b = New-Object System.Drawing.Bitmap "C:\Users\akclark\$n.png"
  $o = New-Object System.Drawing.Bitmap 768, ([int](768 * $b.Height / $b.Width))
  $g = [System.Drawing.Graphics]::FromImage($o)
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.DrawImage($b, 0, 0, $o.Width, $o.Height)
  $g.Dispose()
  $o.Save("C:\Users\akclark\$n-s.jpg", [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $o.Dispose(); $b.Dispose()
  "$n-s.jpg saved"
}
PS
$S/WindowsPowerShell/v1.0/powershell.exe -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\akclark\dn.ps1' 2>&1 | clean
ls -l $C/pw-*-s.jpg 2>&1 | clean
