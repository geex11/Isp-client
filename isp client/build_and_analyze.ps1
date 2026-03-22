# Build and analyze script for Windows PowerShell
# Run this from the project root (PowerShell):
#   powershell -ExecutionPolicy Bypass -File .\build_and_analyze.ps1

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $root
$logs = Join-Path $root 'build_logs'
if (-not (Test-Path $logs)) { New-Item -ItemType Directory -Path $logs | Out-Null }
$summary = Join-Path $logs 'summary.txt'
"Build and analyze run started: $(Get-Date -Format o)" | Out-File $summary -Encoding utf8

$commands = @(
    @{ Name = 'flutter_doctor'; File = 'flutter'; Args = 'doctor -v' },
    @{ Name = 'pub_get'; File = 'flutter'; Args = 'pub get' },
    @{ Name = 'dart_analyze'; File = 'dart'; Args = 'analyze' },
    @{ Name = 'flutter_analyze'; File = 'flutter'; Args = 'analyze' },
    @{ Name = 'flutter_test'; File = 'flutter'; Args = 'test --reporter=json' },
    @{ Name = 'gradle_refresh'; File = '.\\gradlew.bat'; Args = '--refresh-dependencies'; WorkingDir = 'android' },
    @{ Name = 'gradle_build'; File = '.\\gradlew.bat'; Args = 'assembleDebug'; WorkingDir = 'android' }
)

foreach ($c in $commands) {
    $name = $c.Name
    $outfile = Join-Path $logs ("$name.log")
    # Use explicit indexing to avoid PowerShell parsing issues with ':' in the string
    $fileStr = $c['File']
    $argsStr = $c['Args']
    "-> Running $name: $fileStr $argsStr" | Out-File $summary -Append -Encoding utf8
    try {
        $startInfo = @{ FilePath = $c.File; ArgumentList = $c.Args; RedirectStandardOutput = $outfile; RedirectStandardError = $outfile; NoNewWindow = $true; Wait = $true; PassThru = $true }
        if ($c.ContainsKey('WorkingDir')) { $startInfo['WorkingDirectory'] = (Join-Path $root $c.WorkingDir) }
        $proc = Start-Process @startInfo
        $exit = $proc.ExitCode
        "$name EXITCODE=$exit" | Out-File $summary -Append -Encoding utf8
    } catch {
        "$name FAILED: $($_.Exception.Message)" | Out-File $outfile -Encoding utf8
        "$name EXITCODE=1 (exception)" | Out-File $summary -Append -Encoding utf8
    }
}

"Build and analyze run finished: $(Get-Date -Format o)" | Out-File $summary -Append -Encoding utf8

Write-Host "Done. Logs and summary are in: $logs"
Write-Host "To share results, attach files from the build_logs folder (summary.txt plus any failing logs)."
