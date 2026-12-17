[CmdletBinding()]
param(
    [string]$TlaJar = $env:TLA2TOOLS,
    [switch]$DownloadTlc
)

$ErrorActionPreference = 'Stop'
$node = (Get-Command node.exe -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$java = if ($env:JAVA) { $env:JAVA } else { 'java.exe' }
$java = (Get-Command $java -CommandType Application -ErrorAction Stop | Select-Object -First 1).Source
$entry = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '../../../skills/statechart/scripts/statechart.ts')).Path
$runDir = Join-Path ([IO.Path]::GetTempPath()) ('pstack-retry-' + [guid]::NewGuid().ToString('N'))
if (!$DownloadTlc -and !$TlaJar) {
    throw 'Supply -TlaJar with the pinned tla2tools.jar path, or use -DownloadTlc to fetch it once for this run.'
}
New-Item -ItemType Directory -Path $runDir | Out-Null
Write-Output "Reports: $runDir"
if ($DownloadTlc) {
    $TlaJar = Join-Path $runDir 'tla2tools.jar'
    Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/tlaplus/tlaplus/releases/download/v1.7.4/tla2tools.jar' -OutFile $TlaJar -TimeoutSec 60
}
$TlaJar = (Resolve-Path -LiteralPath $TlaJar).Path
if ((Get-FileHash -Algorithm SHA256 -LiteralPath $TlaJar).Hash -ne '936a262061c914694dfd669a543be24573c45d5aa0ff20a8b96b23d01e050e88') {
    throw 'Expected the TLC jar pinned in pstack 0.15.51. Check the file and its version.'
}

$previousJar = $env:TLA2TOOLS
$previousJava = $env:JAVA
try {
    $env:TLA2TOOLS = $TlaJar
    $env:JAVA = $java
    # 两个预期失败的模型是本次检查的阳性对照。
    $PSNativeCommandUseErrorActionPreference = $false
    $cases = @(
        @{ Mode = 'Before'; Exit = 1; Expected = '## NoFalseSuccess breaks'; Steps = 3 }
        @{ Mode = 'After'; Exit = 1; Expected = '## AtMostOnce breaks'; Steps = 5 }
        @{ Mode = 'Receiver'; Exit = 0; Expected = '## Rules that hold'; Steps = 0 }
    )
    foreach ($case in $cases) {
        $mode = $case.Mode
        $out = Join-Path $runDir $mode
        $spec = Join-Path $PSScriptRoot 'Retry.tla'
        $config = Join-Path $PSScriptRoot "$mode.cfg"
        & $node --disable-warning=ExperimentalWarning $entry $spec --config $config --out $out
        $code = $LASTEXITCODE
        if ($code -ne $case.Exit) { throw "Unexpected exit code for $mode ($code)" }
        $report = Get-Content -LiteralPath (Join-Path $out 'report.md') -Raw -Encoding utf8
        if (!$report.Contains($case.Expected) -or $report.Contains('Rules not checked')) {
            throw "Missing verdict or incomplete run for $mode"
        }
        if ($case.Steps -gt 0 -and !$report.Contains("The shortest path has $($case.Steps) steps")) {
            throw "Unexpected counterexample for $mode"
        }
        if ($code -eq 0 -and ($report -notmatch '\bAtMostOnce\b' -or $report -notmatch '\bNoFalseSuccess\b')) {
            throw 'The receiver case must check both properties.'
        }
    }
    Write-Output 'All three outcomes matched. The model allows Unknown and does not prove delivery.'
} finally {
    $env:TLA2TOOLS = $previousJar
    $env:JAVA = $previousJava
}
