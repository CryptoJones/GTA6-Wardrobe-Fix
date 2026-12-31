# Restore the viper DLL after the Test 1 isolation run.
$mods = 'C:\Users\akclark\source\repos\git.vodka.build\target\release\mods'
$quarantine = 'C:\Users\akclark\source\repos\GTA6-Wardobe-Fix\analysis\quarantine'
$source = Join-Path $quarantine 'viper_appearance_menu.dll'
$target = Join-Path $mods 'viper_appearance_menu.dll'

if (-not (Test-Path -LiteralPath $source)) { throw "Quarantined DLL missing: $source" }
$expected = '937C52B93DC348E0961E857A76B037C4D8C60CFF7A1FDE1C7BD61E43BD7A7640'
$actual = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
if ($actual -ne $expected) { throw "Hash mismatch: $actual" }
Move-Item -LiteralPath $source -Destination $target -Force
Write-Output "restored: $target"
