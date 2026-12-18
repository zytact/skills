param(
    [string]$Reason = "stop-suspend active background run",
    [string]$ReadyFile = ""
)

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class KeepAwake {
    public const uint ES_CONTINUOUS = 0x80000000;
    public const uint ES_SYSTEM_REQUIRED = 0x00000001;

    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct REASON_CONTEXT {
        public uint Version;
        public uint Flags;
        [MarshalAs(UnmanagedType.LPWStr)]
        public string SimpleReasonString;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern uint SetThreadExecutionState(uint esFlags);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr PowerCreateRequest(ref REASON_CONTEXT Context);

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern bool PowerSetRequest(IntPtr PowerRequest, int RequestType);
}
"@

$ctx = New-Object KeepAwake+REASON_CONTEXT
$ctx.Version = 0
$ctx.Flags = 1
$ctx.SimpleReasonString = $Reason

$handle = [KeepAwake]::PowerCreateRequest([ref]$ctx)
$okSys = [KeepAwake]::PowerSetRequest($handle, 1)
$okExec = [KeepAwake]::PowerSetRequest($handle, 3)
$es = [KeepAwake]::SetThreadExecutionState([KeepAwake]::ES_CONTINUOUS -bor [KeepAwake]::ES_SYSTEM_REQUIRED)

$status = [ordered]@{
    pid = $PID
    handle = $handle.ToInt64()
    system_required = $okSys
    execution_required = $okExec
    execution_state = $es
} | ConvertTo-Json -Compress

if ($ReadyFile) {
    Set-Content -Path $ReadyFile -Value $status -Encoding UTF8
}

Write-Output $status

while ($true) {
    Start-Sleep -Seconds 30
    [void][KeepAwake]::SetThreadExecutionState([KeepAwake]::ES_CONTINUOUS -bor [KeepAwake]::ES_SYSTEM_REQUIRED)
}
