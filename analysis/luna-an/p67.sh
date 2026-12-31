#!/bin/bash
U=/mnt/c/Users/akclark
PS=/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe
rm -f "$U"/e7s-*.jpg
cat > "$U/resize7.ps1" <<'EOF'
Add-Type -AssemblyName System.Drawing
foreach ($n in @('base','down','f10','enter','enter2','final')) {
  $src = "C:\Users\akclark\e7-$n.png"
  if (-not (Test-Path $src)) { Write-Output "missing $n"; continue }
  $b = New-Object System.Drawing.Bitmap $src
  $w = [int](1000); $h = [int]($b.Height * $w / $b.Width)
  $t = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($t)
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.DrawImage($b, 0, 0, $w, $h)
  $g.Dispose()
  $dst = "C:\Users\akclark\e7s-$n.jpg"
  $t.Save($dst, [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $q = [System.Drawing.Imaging.Encoder]::Quality
  $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter($q, [long]72)
  $t.Save($dst, $null)
  $t.Dispose(); $b.Dispose()
  Write-Output ("  {0} -> {1} ({2} bytes)" -f $n, $dst, (Get-Item $dst).Length)
}
EOF
"$PS" -NoProfile -ExecutionPolicy Bypass -File 'C:\Users\akclark\resize7.ps1' 2>&1 | tr -cd '\11\12\15\40-\176'
