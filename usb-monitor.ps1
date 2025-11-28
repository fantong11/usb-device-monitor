<#
.SYNOPSIS
    Monitors USB and PnP device connection events in real-time.

.DESCRIPTION
    This script uses a polling mechanism to detect changes in connected PnP devices.
    It provides visual feedback (console colors), audio alerts (beeps), and logs events to a file.
    Useful for identifying faulty cables, loose connections, or "phantom" device disconnects.

.PARAMETER LogPath
    Path to the log file. Default is "usb-log.txt" in the script's directory.

.PARAMETER Interval
    Polling interval in seconds. Default is 1 second.

.PARAMETER Silent
    If specified, disables the beep sound alerts.

.EXAMPLE
    .\usb-monitor.ps1
    Starts monitoring with default settings.

.EXAMPLE
    .\usb-monitor.ps1 -LogPath "C:\Logs\usb.log" -Silent
    Starts monitoring, saves logs to C:\Logs, and disables sound.
#>

param (
    [string]$LogPath = "$PSScriptRoot\usb-log.txt",
    [int]$Interval = 1,
    [switch]$Silent
)

# Helper function to log and display
function Log-Event {
    param (
        [string]$Message,
        [string]$Color,
        [string]$Type
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logLine = "[$timestamp] [$Type] $Message"
    
    # Display on console
    Write-Host "[$timestamp] " -NoNewline -ForegroundColor Gray
    Write-Host "[$Type] " -NoNewline -ForegroundColor $Color
    Write-Host $Message -ForegroundColor White

    # Write to file
    try {
        $logLine | Out-File -FilePath $LogPath -Append -Encoding utf8 -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not write to log file: $_"
    }
}

Clear-Host
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   USB / PnP Device Monitor (Pro)       " -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Logging to: $LogPath" -ForegroundColor Gray
if ($Silent) {
    Write-Host "Sound: Disabled" -ForegroundColor DarkGray
}
else {
    Write-Host "Sound: Enabled" -ForegroundColor DarkGray
}
Write-Host "Initializing... Please wait." -ForegroundColor Yellow

# Initial Snapshot
$lastDevices = @{}
Get-PnpDevice -PresentOnly | ForEach-Object { $lastDevices[$_.InstanceId] = $_.FriendlyName }

Write-Host "Monitor Active. Waiting for changes..." -ForegroundColor Green
Write-Host "----------------------------------------" -ForegroundColor DarkGray

try {
    while ($true) {
        Start-Sleep -Seconds $Interval
        
        # Get current list
        $currentDevices = @{}
        $currentList = Get-PnpDevice -PresentOnly
        $currentList | ForEach-Object { $currentDevices[$_.InstanceId] = $_.FriendlyName }

        # Check for NEW devices
        foreach ($id in $currentDevices.Keys) {
            if (-not $lastDevices.ContainsKey($id)) {
                $name = $currentDevices[$id]
                Log-Event -Type "CONNECTED" -Color "Green" -Message "$name"
                if (-not $Silent) { [Console]::Beep(1000, 200) }
            }
        }

        # Check for REMOVED devices
        foreach ($id in $lastDevices.Keys) {
            if (-not $currentDevices.ContainsKey($id)) {
                $name = $lastDevices[$id]
                Log-Event -Type "DISCONNECTED" -Color "Red" -Message "$name"
                if (-not $Silent) { [Console]::Beep(500, 200) }
            }
        }

        # Update snapshot
        $lastDevices = $currentDevices
    }
}
finally {
    Write-Host "`nMonitor stopped." -ForegroundColor Cyan
}
