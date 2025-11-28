# USB / PnP Device Monitor

A lightweight, robust PowerShell script to monitor USB and PnP device connections in real-time. 

Designed to help you identify **"phantom" disconnects**, faulty cables, or simply track what devices are connecting to your Windows machine.

## Features

-   **Real-time Monitoring**: Detects device changes instantly using efficient polling.
-   **Visual Feedback**: Clear, color-coded console output (Green for Connect, Red for Disconnect).
-   **Audio Alerts**: Distinct beeps for connection and disconnection events (can be silenced).
-   **Auto-Logging**: Automatically saves all events to a log file for later review.
-   **Robust**: Uses `Get-PnpDevice` snapshots instead of WMI events for maximum reliability across different Windows versions.

## Usage

1.  Download `usb-monitor.ps1`.
2.  Open PowerShell.
3.  Run the script:

```powershell
.\usb-monitor.ps1
```

### Advanced Options

You can customize the behavior using parameters:

```powershell
# Save logs to a specific location
.\usb-monitor.ps1 -LogPath "C:\MyLogs\usb-events.txt"

# Run silently (no beeps)
.\usb-monitor.ps1 -Silent

# Check for changes every 0.5 seconds (Default is 1s)
.\usb-monitor.ps1 -Interval 0.5
```

## Requirements

-   Windows 10 / 11
-   PowerShell 5.1 or later

## License

MIT License. Feel free to use and modify.
