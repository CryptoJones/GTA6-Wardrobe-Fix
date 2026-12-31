Add-Type -AssemblyName System.Drawing
$b = New-Object System.Drawing.Bitmap 'C:\Users\akclark\pw-printwin.png'
$w = 436; $h = 64; $x0 = 1100; $y0 = 800
$ow = $w * 3; $oh = $h * 3
$o = New-Object System.Drawing.Bitmap $ow, $oh
$g = [System.Drawing.Graphics]::FromImage($o)
$g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
$dst = New-Object System.Drawing.Rectangle 0, 0, $ow, $oh
$src = New-Object System.Drawing.Rectangle $x0, $y0, $w, $h
$g.DrawImage($b, $dst, $src, [System.Drawing.GraphicsUnit]::Pixel)
$g.Dispose()
$o.Save('C:\Users\akclark\crop-br.jpg', [System.Drawing.Imaging.ImageFormat]::Jpeg)
$o.Dispose(); $b.Dispose()
"crop ok $ow x $oh"
