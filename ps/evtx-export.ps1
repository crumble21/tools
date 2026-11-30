[CmdletBinding()]
param(
    [string]$ExportDir = "C:\IT"
)

$splitter = "_"
$extension = ".evtx"
$format_stamp_timedate = "yyyyMMdd-HHmmss"
$hostname = $env:COMPUTERNAME.ToLower()
$nowUtc = (Get-Date).ToUniversalTime()
$stamp_timedate = $nowUtc.ToString($format_stamp_timedate) + "Z"
$logMap = [ordered]@{ System = "syslog"; Application = "applog" }

function New-LogFileName {
    param(
        [string]$HostName,
        [string]$TimeStamp,
        [string]$LogType,
        [string]$Splitter = "_",
        [string]$Extension = ".evtx"
    )

    $parts = @($HostName, $TimeStamp, $LogType) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }

    return ($parts -join $Splitter) + $Extension
}

if (-not (Test-Path $ExportDir)) {
    New-Item -Path $ExportDir -ItemType Directory | Out-Null
}

foreach ($logName in $logMap.Keys) {
    $fileName = New-LogFileName -HostName $hostname -TimeStamp $stamp_timedate -LogType $logMap[$logName] -Splitter $splitter -Extension $extension
    $outputPath = Join-Path $ExportDir $fileName

    wevtutil epl $logName $outputPath /ow:true

    if ($LASTEXITCODE -ne 0) {
        Write-Warning ("wevtutil failed for " + $logName + " exit code " + $LASTEXITCODE)
    }
    else {
        $outputPath
    }
}
