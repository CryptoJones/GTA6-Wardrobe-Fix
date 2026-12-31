Add-Type -AssemblyName System.Drawing
function Diff($a,$b) {
  try {
    $w = [Math]::Min($a.Width,$b.Width); $ht = [Math]::Min($a.Height,$b.Height)
    return "RAN w=$w h=$ht"
  } catch { return "EXC: " + $_.Exception.Message }
}
$b1 = New-Object System.Drawing.Bitmap 100,100
$b2 = New-Object System.Drawing.Bitmap 100,100
"hastable test:"
$h = @{Ok=$true; Bmp=$b1}
"  type=" + $h.GetType().FullName + " bmp=" + ($h.Bmp -is [System.Drawing.Bitmap]) + " w=" + $h.Bmp.Width
"CALL: " + (Diff $h.Bmp $b2)
"alias: " + (Get-Alias Diff -ErrorAction SilentlyContinue).Definition
"cmdlet: " + (Get-Command Diff -ErrorAction SilentlyContinue).CommandType
