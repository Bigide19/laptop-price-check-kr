# Read-only spec and condition report for the Windows laptop this runs on.
# Prints no serial number, UUID or product key: the output is meant to be pasted into chats.
# Runs in Windows PowerShell 5.1 without admin; sections that need admin say so instead of failing.
#   powershell -ExecutionPolicy Bypass -File scripts\win_spec.ps1

$ErrorActionPreference = 'SilentlyContinue'
function Line($k, $v) { if ($null -eq $v -or "$v" -eq '') { $v = '(unknown)' }; Write-Output ("{0}: {1}" -f $k, $v) }

Write-Output '## Model'
$cs   = Get-CimInstance Win32_ComputerSystem
$prod = Get-CimInstance Win32_ComputerSystemProduct
$bios = Get-CimInstance Win32_BIOS
Line 'manufacturer' $cs.Manufacturer
Line 'model' $cs.Model
# Lenovo puts the marketing name (e.g. "ThinkPad X1 Carbon Gen 11") in Version and a machine type in Name.
Line 'product_version' $prod.Version
Line 'system_sku' $cs.SystemSKUNumber
Line 'bios_release' $bios.ReleaseDate
$os = Get-CimInstance Win32_OperatingSystem
Line 'os' ("{0} {1}" -f $os.Caption, $os.Version)

Write-Output ''
Write-Output '## CPU, memory, GPU'
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Line 'cpu' $cpu.Name.Trim()
Line 'cpu_cores_threads' ("{0}C/{1}T" -f $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors)
$mods = @(Get-CimInstance Win32_PhysicalMemory)
$totalGB = [math]::Round(($mods | Measure-Object Capacity -Sum).Sum / 1GB)
Line 'memory_total_gb' $totalGB
# Slot count hints at upgradability; soldered RAM often reports one module or a blank DeviceLocator.
Line 'memory_modules' (($mods | ForEach-Object { "{0}GB {1}MT/s [{2}]" -f [math]::Round($_.Capacity/1GB), $_.Speed, $_.DeviceLocator }) -join '; ')
$gpus = Get-CimInstance Win32_VideoController
Line 'gpu' (($gpus | ForEach-Object { $_.Name }) -join '; ')

Write-Output ''
Write-Output '## Display'
$panel = Get-CimInstance -Namespace root\wmi WmiMonitorBasicDisplayParams | Where-Object { $_.Active } | Select-Object -First 1
if ($panel -and $panel.MaxHorizontalImageSize -gt 0) {
  $diag = [math]::Sqrt([math]::Pow($panel.MaxHorizontalImageSize, 2) + [math]::Pow($panel.MaxVerticalImageSize, 2)) / 2.54
  Line 'panel_size_inch_approx' ([math]::Round($diag, 1))
}
$g = $gpus | Where-Object { $_.CurrentHorizontalResolution } | Select-Object -First 1
Line 'current_resolution' ("{0}x{1} @{2}Hz" -f $g.CurrentHorizontalResolution, $g.CurrentVerticalResolution, $g.CurrentRefreshRate)

Write-Output ''
Write-Output '## Storage'
foreach ($d in Get-PhysicalDisk) {
  Line 'disk' ("{0} {1}GB {2} {3} health={4}" -f $d.FriendlyName, [math]::Round($d.Size/1GB), $d.MediaType, $d.BusType, $d.HealthStatus)
  $rc = $d | Get-StorageReliabilityCounter
  if ($rc) { Line '  wear_pct' $rc.Wear; Line '  power_on_hours' $rc.PowerOnHours } else { Line '  wear_pct' '(needs admin)' }
}

Write-Output ''
Write-Output '## Battery'
$xml = Join-Path $env:TEMP 'lpc_battery.xml'
powercfg /batteryreport /xml /output $xml | Out-Null
if (Test-Path $xml) {
  [xml]$r = Get-Content $xml
  $b = $r.BatteryReport.Batteries.Battery | Select-Object -First 1
  if ($b) {
    Line 'design_mWh' $b.DesignCapacity
    Line 'full_charge_mWh' $b.FullChargeCapacity
    if ([int]$b.DesignCapacity -gt 0) { Line 'health_pct' ([math]::Round([int]$b.FullChargeCapacity * 100 / [int]$b.DesignCapacity, 1)) }
    # Many vendors leave CycleCount at 0; treat 0 as "not reported", not as a new battery.
    Line 'cycle_count' $b.CycleCount
  } else { Line 'battery' '(none found)' }
  Remove-Item $xml -Force
} else { Line 'battery' '(powercfg report failed)' }

Write-Output ''
Write-Output '## Management and licensing (matters when buying an ex-company laptop)'
$ds = dsregcmd /status
foreach ($k in 'AzureAdJoined', 'DomainJoined', 'EnterpriseJoined', 'WorkplaceJoined') {
  $m = $ds | Select-String ("^\s*{0}\s*:\s*(\S+)" -f $k) | Select-Object -First 1
  if ($m) { Line $k $m.Matches[0].Groups[1].Value }
}
$enr = Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Enrollments' | ForEach-Object { Get-ItemProperty $_.PSPath } |
  Where-Object { $_.ProviderID } | ForEach-Object { $_.ProviderID } | Sort-Object -Unique
# Count only: a custom ProviderID can name the employer.
Line 'mdm_enrolled' ($(if ($enr) { "yes ($(@($enr).Count))" } else { 'no' }))
# An Autopilot profile re-enrolls the laptop into the company after a reset, like Apple DEP.
# Print yes/no only: the tenant domain names the employer.
$ap = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Provisioning\Diagnostics\Autopilot'
Line 'autopilot_assigned' ($(if ($ap.CloudAssignedTenantDomain -or $ap.CloudAssignedTenantId) { 'yes' } else { 'no' }))
$lic = Get-CimInstance SoftwareLicensingProduct -Filter "PartialProductKey IS NOT NULL" |
  Where-Object { $_.Name -like 'Windows*' } | Select-Object -First 1
# VOLUME_KMSCLIENT or VOLUME_MAK means a company license that leaves with the company; OEM_DM is tied to the board.
Line 'windows_license_channel' $lic.Description
Line 'windows_license_status' ($(switch ($lic.LicenseStatus) { 1 {'licensed'} 0 {'unlicensed'} default {"code $($lic.LicenseStatus)"} }))
$bl = Get-BitLockerVolume -MountPoint $env:SystemDrive
Line 'bitlocker' ($(if ($bl) { $bl.ProtectionStatus } else { '(needs admin)' }))
