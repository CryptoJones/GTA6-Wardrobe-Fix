Add-Type -AssemblyName System.Drawing
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
Get-ChildItem C:\Users\akclark\e6-*.png | ForEach-Object {
  $src = [System.Drawing.Image]::FromFile($_.FullName)
  $w = 1000
  $h = [int]($src.Height * $w / $src.Width)
  $bmp = New-Object System.Drawing.Bitmap $w, $h
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.DrawImage($src, 0, 0, $w, $h)
  $g.Dispose()
  $src.Dispose()
  $out = $_.FullName -replace '\.png$', '.jpg'
  $ep = New-Object System.Drawing.Imaging.EncoderParameters 1
  $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter ([System.Drawing.Imaging.Encoder]::Quality), ([long]78)
  $bmp.Save($out, $codec, $ep)
  $bmp.Dispose()
  Write-Output ("{0} -> {1} ({2} bytes)" -f $_.Name, (Split-Path $out -Leaf), (Get-Item $out).Length)
}