param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("start", "stop", "status")]
    [string]$Action,
    [string]$Reason = "stop-suspend active background run"
)

$ErrorActionPreference = "Stop"

$stateRoot = if ($env:XDG_STATE_HOME) {
    Join-Path $env:XDG_STATE_HOME "stop-suspend"
} else {
    Join-Path $HOME ".local\state\stop-suspend"
}
$statePath = Join-Path $stateRoot "state.json"
$daemonScript = Join-Path $PSScriptRoot "keep-awake.ps1"

function Get-PowerSettingSeconds {
    param(
        [string]$Subgroup,
        [string]$Setting
    )
    $lines = powercfg /query SCHEME_CURRENT $Subgroup $Setting
    $acLine = $lines | Select-String "Current AC Power Setting Index:\s*0x([0-9a-fA-F]+)"
    $dcLine = $lines | Select-String "Current DC Power Setting Index:\s*0x([0-9a-fA-F]+)"
    if (-not $acLine -or -not $dcLine) {
        throw "Failed to parse powercfg output for $Subgroup $Setting"
    }
    return [ordered]@{
        ac = [Convert]::ToInt32($acLine.Matches[0].Groups[1].Value, 16)
        dc = [Convert]::ToInt32($dcLine.Matches[0].Groups[1].Value, 16)
    }
}

function Set-PowerSettingSeconds {
    param(
        [string]$Subgroup,
        [string]$Setting,
        [int]$AcSeconds,
        [int]$DcSeconds
    )
    powercfg /setacvalueindex SCHEME_CURRENT $Subgroup $Setting $AcSeconds | Out-Null
    powercfg /setdcvalueindex SCHEME_CURRENT $Subgroup $Setting $DcSeconds | Out-Null
}

function Get-LiveDaemon {
    param([int]$ProcessId)
    if ($ProcessId -le 0) {
        return $null
    }
    $proc = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue
    if ($proc -and $proc.ProcessName -match "powershell|pwsh") {
        return $proc
    }
    return $null
}

function Format-Duration {
    param([int]$Seconds)
    if ($Seconds -eq 0) {
        return "0 (never)"
    }
    if ($Seconds % 60 -eq 0) {
        return "$([int]($Seconds / 60)) min"
    }
    return "$Seconds sec"
}

if ($Action -eq "start") {
    New-Item -ItemType Directory -Path $stateRoot -Force | Out-Null

    $existing = if (Test-Path $statePath) {
        Get-Content -Path $statePath -Raw | ConvertFrom-Json
    } else {
        $null
    }

    if ($existing) {
        $backup = [ordered]@{
            standby_ac_sec = [int]$existing.standby_ac_sec
            standby_dc_sec = [int]$existing.standby_dc_sec
            hibernate_ac_sec = [int]$existing.hibernate_ac_sec
            hibernate_dc_sec = [int]$existing.hibernate_dc_sec
        }
        $live = Get-LiveDaemon -ProcessId ([int]$existing.pid)
    } else {
        $standby = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE"
        $hibernate = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE"
        $backup = [ordered]@{
            standby_ac_sec = $standby.ac
            standby_dc_sec = $standby.dc
            hibernate_ac_sec = $hibernate.ac
            hibernate_dc_sec = $hibernate.dc
        }
        $live = $null
    }

    Set-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE" -AcSeconds 0 -DcSeconds 0
    Set-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE" -AcSeconds 0 -DcSeconds 0
    powercfg /setactive SCHEME_CURRENT | Out-Null

    $daemonInfo = $null
    if ($live) {
        $daemonPid = $live.Id
        $daemonInfo = "reused existing daemon"
    } else {
        $readyFile = Join-Path $stateRoot "ready-$PID.json"
        if (Test-Path $readyFile) {
            Remove-Item -Path $readyFile -Force
        }
        $proc = Start-Process -FilePath "powershell.exe" -ArgumentList @(
            "-NoProfile",
            "-ExecutionPolicy", "Bypass",
            "-File", $daemonScript,
            "-Reason", $Reason,
            "-ReadyFile", $readyFile
        ) -WindowStyle Hidden -PassThru

        $deadline = (Get-Date).AddSeconds(10)
        while (-not (Test-Path $readyFile) -and (Get-Date) -lt $deadline) {
            Start-Sleep -Milliseconds 100
        }
        if (-not (Test-Path $readyFile)) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            throw "Keep-awake daemon did not signal readiness within 10s"
        }
        $ready = Get-Content -Path $readyFile -Raw | ConvertFrom-Json
        Remove-Item -Path $readyFile -Force -ErrorAction SilentlyContinue
        if (-not $ready.system_required -or -not $ready.execution_required) {
            Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue
            throw "Kernel power request failed: system_required=$($ready.system_required) execution_required=$($ready.execution_required)"
        }
        $daemonPid = $proc.Id
        $daemonInfo = "SystemRequired=$($ready.system_required) ExecutionRequired=$($ready.execution_required) ES=$($ready.execution_state)"
    }

    $state = [ordered]@{
        pid = $daemonPid
        reason = $Reason
        started_at = (Get-Date).ToString("o")
        standby_ac_sec = $backup.standby_ac_sec
        standby_dc_sec = $backup.standby_dc_sec
        hibernate_ac_sec = $backup.hibernate_ac_sec
        hibernate_dc_sec = $backup.hibernate_dc_sec
    }
    $state | ConvertTo-Json | Set-Content -Path $statePath -Encoding UTF8

    $curStandby = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE"
    $curHibernate = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE"
    $curVideo = Get-PowerSettingSeconds -Subgroup "SUB_VIDEO" -Setting "VIDEOIDLE"

    Write-Output "stop-suspend active (pid=$daemonPid, $daemonInfo)"
    Write-Output "Saved timers: standby AC=$(Format-Duration $backup.standby_ac_sec) DC=$(Format-Duration $backup.standby_dc_sec), hibernate AC=$(Format-Duration $backup.hibernate_ac_sec) DC=$(Format-Duration $backup.hibernate_dc_sec)"
    Write-Output "Current timers: standby AC=$(Format-Duration $curStandby.ac) DC=$(Format-Duration $curStandby.dc), hibernate AC=$(Format-Duration $curHibernate.ac) DC=$(Format-Duration $curHibernate.dc)"
    Write-Output "Display off (untouched): AC=$(Format-Duration $curVideo.ac) DC=$(Format-Duration $curVideo.dc)"
    exit 0
}

if ($Action -eq "stop") {
    if (-not (Test-Path $statePath)) {
        Write-Output "stop-suspend is not active (no state file at $statePath)"
        exit 0
    }

    $state = Get-Content -Path $statePath -Raw | ConvertFrom-Json
    $live = Get-LiveDaemon -ProcessId ([int]$state.pid)
    if ($live) {
        Stop-Process -Id $live.Id -Force
        $daemonStatus = "stopped pid $($live.Id)"
    } else {
        $daemonStatus = "daemon pid $($state.pid) already exited"
    }

    Set-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE" -AcSeconds ([int]$state.standby_ac_sec) -DcSeconds ([int]$state.standby_dc_sec)
    Set-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE" -AcSeconds ([int]$state.hibernate_ac_sec) -DcSeconds ([int]$state.hibernate_dc_sec)
    powercfg /setactive SCHEME_CURRENT | Out-Null

    Remove-Item -Path $statePath -Force

    $curStandby = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE"
    $curHibernate = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE"

    Write-Output "stop-suspend stopped ($daemonStatus)"
    Write-Output "Restored timers: standby AC=$(Format-Duration $curStandby.ac) DC=$(Format-Duration $curStandby.dc), hibernate AC=$(Format-Duration $curHibernate.ac) DC=$(Format-Duration $curHibernate.dc)"
    exit 0
}

if ($Action -eq "status") {
    $curStandby = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "STANDBYIDLE"
    $curHibernate = Get-PowerSettingSeconds -Subgroup "SUB_SLEEP" -Setting "HIBERNATEIDLE"
    $curVideo = Get-PowerSettingSeconds -Subgroup "SUB_VIDEO" -Setting "VIDEOIDLE"

    if (Test-Path $statePath) {
        $state = Get-Content -Path $statePath -Raw | ConvertFrom-Json
        $live = Get-LiveDaemon -ProcessId ([int]$state.pid)
        $daemonState = if ($live) { "running (pid=$($live.Id))" } else { "not running (stale pid=$($state.pid))" }
        Write-Output "stop-suspend: active, daemon $daemonState"
        Write-Output "Reason: $($state.reason)"
        Write-Output "Saved timers: standby AC=$(Format-Duration ([int]$state.standby_ac_sec)) DC=$(Format-Duration ([int]$state.standby_dc_sec)), hibernate AC=$(Format-Duration ([int]$state.hibernate_ac_sec)) DC=$(Format-Duration ([int]$state.hibernate_dc_sec))"
    } else {
        Write-Output "stop-suspend: inactive"
    }
    Write-Output "Current timers: standby AC=$(Format-Duration $curStandby.ac) DC=$(Format-Duration $curStandby.dc), hibernate AC=$(Format-Duration $curHibernate.ac) DC=$(Format-Duration $curHibernate.dc)"
    Write-Output "Display off: AC=$(Format-Duration $curVideo.ac) DC=$(Format-Duration $curVideo.dc)"
    exit 0
}
