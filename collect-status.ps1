# Shrimp Status Monitor Data Collection Script
# Runs every 30 seconds to update monitoring page data

$monitorDir = "E:\openclaw\monitor"
$dataFile = "$monitorDir\status-data.json"

function Get-ContextUsage {
    try {
        # Read from OpenClaw session status
        # For now, return simulated data
        return @{
            used = 108964
            total = 200000
            percentage = 54
        }
    } catch {
        Write-Host "Failed to get context usage: $_"
        return $null
    }
}

function Get-ProcessStatus {
    # Check PinchTab process
    $pinchtabProcess = Get-Process -Name "chrome" -ErrorAction SilentlyContinue | Where-Object {
        $_.CommandLine -like "*pinchtab*"
    }
    
    $pinchtabStatus = if ($pinchtabProcess) { "Running" } else { "Stopped" }
    
    return @{
        count = if ($pinchtabProcess) { 1 } else { 0 }
        pinchtab = $pinchtabStatus
    }
}

function Get-HeartbeatStatus {
    try {
        $heartbeatFile = "E:\openclaw\memory\heartbeat-state.json"
        if (Test-Path $heartbeatFile) {
            $heartbeat = Get-Content $heartbeatFile | ConvertFrom-Json
            
            $now = Get-Date
            $nextCheck = if ($now.Hour -lt 8) {
                "08:00 (Morning Brief)"
            } elseif ($now.Hour -lt 22) {
                "22:00 (Summary)"
            } else {
                "Tomorrow 08:00"
            }
            
            return @{
                status = "Normal"
                nextCheck = $nextCheck
                lastBotLearn = $heartbeat.lastChecks.BotLearnCheck
            }
        }
    } catch {
        Write-Host "Failed to read heartbeat status: $_"
    }
    
    return @{
        status = "Unknown"
        nextCheck = "--"
    }
}

# Main loop
Write-Host "Shrimp Status Monitor Started..."
Write-Host "Data file: $dataFile"
Write-Host "Press Ctrl+C to stop"
Write-Host ""

while ($true) {
    try {
        $status = @{
            timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
            context = Get-ContextUsage
            model = "Claude Opus 4-6"
            tokens = @{
                input = 26000
                output = 138
            }
            cache = @{
                hit = 82
                cached = 115000
            }
            heartbeat = Get-HeartbeatStatus
            processes = Get-ProcessStatus
        }
        
        $status | ConvertTo-Json -Depth 10 | Out-File -FilePath $dataFile -Encoding UTF8
        
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Data updated"
        
        Start-Sleep -Seconds 30
        
    } catch {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Error: $_" -ForegroundColor Red
        Start-Sleep -Seconds 30
    }
}
