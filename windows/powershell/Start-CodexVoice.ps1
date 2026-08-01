[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$VoiceShortcut,
    [string[]]$AppIds = @(
        'OpenAI.Codex_2p2nqsd0c76g0!App',
        'OpenAI.ChatGPT_2p2nqsd0c76g0!App'
    ),
    [int]$LaunchDelayMilliseconds = 3000,
    [int]$FocusDelayMilliseconds = 500
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Community proof of concept. Untested on physical hardware.
# SendKeys syntax examples:
#   ^%v  = Ctrl+Alt+V
#   ^+v  = Ctrl+Shift+V
#   %v   = Alt+V

Add-Type -AssemblyName System.Windows.Forms

$wshell = New-Object -ComObject WScript.Shell
$processNames = @('ChatGPT', 'OpenAI.ChatGPT')
$explorerPath = Join-Path ([Environment]::GetFolderPath('Windows')) 'explorer.exe'

if (-not (Test-Path -LiteralPath $explorerPath -PathType Leaf)) {
    throw 'Could not resolve the trusted Windows Explorer path.'
}

function Find-TargetProcess {
    foreach ($name in $processNames) {
        $process = Get-Process -Name $name -ErrorAction SilentlyContinue |
            Where-Object { $_.MainWindowHandle -ne 0 } |
            Select-Object -First 1
        if ($process) { return $process }
    }
    return $null
}

$target = Find-TargetProcess

if (-not $target) {
    foreach ($appId in $AppIds) {
        try {
            Start-Process -FilePath $explorerPath -ArgumentList "shell:AppsFolder\$appId"
            Start-Sleep -Milliseconds $LaunchDelayMilliseconds
            $target = Find-TargetProcess
            if ($target) { break }
        }
        catch {
            Write-Verbose "Launch attempt failed: $($_.Exception.Message)"
        }
    }
}

if (-not $target) {
    throw 'Could not find or launch ChatGPT. Verify the AppsFolder ID with Get-StartApps and update -AppIds.'
}

$activated = $wshell.AppActivate($target.Id)
if (-not $activated) {
    throw "Found process $($target.ProcessName), but Windows would not activate its window."
}

Start-Sleep -Milliseconds $FocusDelayMilliseconds
[System.Windows.Forms.SendKeys]::SendWait($VoiceShortcut)

Write-Output "Sent configured Voice shortcut to $($target.ProcessName)."
