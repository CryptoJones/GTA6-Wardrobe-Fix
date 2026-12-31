$ErrorActionPreference = 'Continue'
$taskName = 'VodkaConsole'
Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction SilentlyContinue
$action = New-ScheduledTaskAction -Execute 'C:\Users\akclark\vodka-headless.bat' -WorkingDirectory 'C:\Users\akclark\source\repos\git.vodka.build\target\release'
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(10)
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
Write-Output ('registering as user akclark, interactive logon')
Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Settings $settings -User 'akclark' -RunLevel Highest -Force | Out-Null
$t = Get-ScheduledTask -TaskName $taskName
Write-Output ('LogonType=' + $t.Principal.LogonType + ' RunLevel=' + $t.Principal.RunLevel + ' State=' + $t.State)
Start-ScheduledTask -TaskName $taskName
Start-Sleep -Seconds 20
$i = Get-ScheduledTaskInfo -TaskName $taskName
Write-Output ('State=' + $t.State + ' LastRun=' + $i.LastRunTime + ' LastResult=' + $i.LastTaskResult + ' NextRun=' + $i.NextRunTime)
Get-Process vodka -ErrorAction SilentlyContinue | ForEach-Object { Write-Output ('PID=' + $_.Id + ' Session=' + $_.SessionId + ' WS=' + [math]::Round($_.WorkingSet64/1MB) + 'MB') }