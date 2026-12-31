#!/bin/bash
clean() { tr -cd '\11\12\15\40-\176'; }
S=/mnt/c/Windows/System32
cat > /mnt/c/Users/akclark/dn2.ps1 <<'PS'
Add-Type -AssemblyName System.Drawing
foreach ($n in @('ei13-base','ei13-final')) {
  $src = "C:\Users\akclark\$n.png"
  if (-not (Test-Path $src)) { Write-Output "missing $src"; continue }
  $b = New-Object System.Drawing.Bitmap($src)
  $ow = 768; $oh = 432
  $r = New-Object System.Drawing.Rectangle(0,0,$ow,$oh)
  $bmp = New-Object System.Drawing.Bitmap($ow,$oh)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.DrawImage($b, $r, 0, 0, $b.Width, $b.Height, [System.Drawing.GraphicsUnit]::Pixel)
  $g.Dispose(); $b.Dispose()
  $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
  $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, 88L)
  $bmp.Save("C:\Users\akclark\$n-s.jpg", $codec, $ep)
  $bmp.Dispose()
  Write-Output "wrote $n-s.jpg"
}
PS
sed -i 's/\r$//' /mnt/c/Users/akclark/dn2.ps1
"$S/schtasks.exe" /Delete /TN VodkaDn /F 2>&1 | clean
"$S/schtasks.exe" /Create /TN VodkaDn /TR 'C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass -File C:\Users\akclark\dn2.ps1' /SC ONCE /ST 23:59 /F 2>&1 | clean
"$S/schtasks.exe" /Run /TN VodkaDn 2>&1 | clean
sleep 25
ls -l /mnt/c/Users/akclark/ei13-*-s.jpg 2>&1 | clean
echo "done"
