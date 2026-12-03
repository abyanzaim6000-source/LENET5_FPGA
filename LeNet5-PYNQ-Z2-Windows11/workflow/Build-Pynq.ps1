[CmdletBinding()]
param(
    [string]$BuildRoot,
    [string]$Vivado = 'C:/Xilinx/Vivado/2022.2/bin/vivado.bat',
    [string]$VitisHls = 'C:/Xilinx/Vitis_HLS/2022.2/bin/vitis_hls.bat',
    [string]$BoardRepo,
    [switch]$HlsOnly,
    [switch]$ResidentWeights,
    [switch]$GlobalSynthesis,
    [switch]$ResumeVivado
)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
if (!$BuildRoot) {
    $BuildRoot = Join-Path ([IO.Path]::GetTempPath()) ('l5-' + [guid]::NewGuid().ToString('N').Substring(0, 6))
}
$BuildRoot = [IO.Path]::GetFullPath($BuildRoot)
if (!$ResumeVivado -and (Test-Path -LiteralPath $BuildRoot)) { throw "Use a new build directory: $BuildRoot" }
if (!$ResumeVivado -and !(Test-Path -LiteralPath $VitisHls -PathType Leaf)) { throw "Vitis HLS launcher not found: $VitisHls" }
if ($ResumeVivado -and $HlsOnly) { throw "Choose either -HlsOnly or -ResumeVivado." }
if (!$HlsOnly -and !(Test-Path -LiteralPath $Vivado -PathType Leaf)) { throw "Vivado launcher not found: $Vivado" }
if (!$ResumeVivado) { $VitisHls = (Resolve-Path -LiteralPath $VitisHls).Path }
if (!$HlsOnly) { $Vivado = (Resolve-Path -LiteralPath $Vivado).Path }
$previousBoardRepo = $env:LENET5_BOARD_REPO
if ($BoardRepo) { $env:LENET5_BOARD_REPO = (Resolve-Path -LiteralPath $BoardRepo).Path }
$previousResident = $env:LENET5_RESIDENT_WEIGHTS
if ($ResidentWeights) { $env:LENET5_RESIDENT_WEIGHTS = '1' } else { $env:LENET5_RESIDENT_WEIGHTS = '0' }
$previousExport = $env:LENET5_EXPORT_IP
if ($HlsOnly) { $env:LENET5_EXPORT_IP = '0' } else { $env:LENET5_EXPORT_IP = '1' }
$previousGlobal = $env:LENET5_GLOBAL_SYNTHESIS
if ($GlobalSynthesis) { $env:LENET5_GLOBAL_SYNTHESIS = '1' } else { $env:LENET5_GLOBAL_SYNTHESIS = '0' }
$buildLock = $null

function Invoke-BuildStep($Tool, [string[]]$ToolArgs, $Directory, $Name, $SuccessMarker) {
    Push-Location -LiteralPath $Directory
    try {
        # Redirect both streams at the native boundary, including progress messages.
        $log = Join-Path $BuildRoot ($Name + '.txt')
        if (Test-Path -LiteralPath $log) {
            Move-Item -LiteralPath $log -Destination ($log + '.' + [guid]::NewGuid().ToString('N').Substring(0, 8))
        }
        Write-Host "$Name -> $log"
        $ErrorActionPreference = 'Continue'
        & $Tool @ToolArgs 2>&1 | ForEach-Object { $_.ToString() } | Set-Content -LiteralPath $log
        if ($LASTEXITCODE -ne 0) { throw "$Name failed (exit $LASTEXITCODE). See $log" }
        if ($SuccessMarker -and !(Select-String -LiteralPath $log -SimpleMatch $SuccessMarker -Quiet)) {
            throw "$Name did not report success. See $log"
        }
    } finally { Pop-Location }
}

try {
    if (!$ResumeVivado) {
        New-Item -ItemType Directory -Path $BuildRoot | Out-Null
    }
    $buildLock = [IO.File]::Open((Join-Path $BuildRoot 'build.lock'), 'OpenOrCreate', 'ReadWrite', 'None')
    $hls = Join-Path $BuildRoot 'hls/lenet5_top_int8'
    $project = Join-Path $BuildRoot 'L5_int8_pynqz2'
    if (!$ResumeVivado) {
        $inputFiles = Get-ChildItem -LiteralPath (Join-Path $repo 'hls') -Directory |
            Where-Object Name -In @('conv_c1','conv_c3','pool','pool_s4','dense_c5','dense_f6','dense_output','lenet5_top_int8') |
            ForEach-Object { Get-ChildItem -LiteralPath (Join-Path $_.FullName 'src') -File }
        $inputFiles += Get-ChildItem -LiteralPath (Join-Path $repo 'hls/lenet5_top_int8') -Filter '*.tcl'
        $inputFiles += Get-ChildItem -LiteralPath (Join-Path $repo 'hls/lenet5_top_int8/tb') -File |
            Where-Object Extension -In @('.cpp','.h')
        $inputFiles += Get-ChildItem -LiteralPath (Join-Path $repo 'L5_int8_pynqz2') -Filter '*.tcl'
        $manifest = foreach ($file in $inputFiles) {
            $relative = $file.FullName.Substring($repo.Length + 1)
            $destination = Join-Path $BuildRoot $relative
            New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
            Copy-Item -LiteralPath $file.FullName -Destination $destination
            [ordered]@{ path = $relative.Replace('\','/'); sha256 = (Get-FileHash -LiteralPath $destination).Hash }
        }
        [ordered]@{ variant = $(if ($ResidentWeights) { 'resident' } else { 'baseline' }); vivado = $Vivado; hls = $VitisHls; files = @($manifest) } |
            ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $BuildRoot 'inputs.json') -Encoding UTF8
        Invoke-BuildStep $VitisHls @('-f','run_hls_int8_pynqz2.tcl') $hls '01-hls' 'Finished Command csynth_design'
        if ($HlsOnly) { return }
    }

    $ip = Join-Path $hls 'lenet5_top_int8_proj/solution1/impl/ip/component.xml'
    if (!(Test-Path -LiteralPath $ip -PathType Leaf)) { throw "Missing exported HLS IP: $ip" }
    foreach ($script in @('create_project','build_lenet5_bd','prepare_synth','build_bitstream')) {
        $existingLog = Join-Path $BuildRoot ($script + '.txt')
        if ($ResumeVivado -and (Test-Path -LiteralPath $existingLog) -and
            (Select-String -LiteralPath $existingLog -SimpleMatch '===BUILD_RESULT: SUCCESS===' -Quiet)) {
            continue
        }
        Invoke-BuildStep $Vivado @('-mode','batch','-source',"${script}_pynqz2.tcl") $project $script '===BUILD_RESULT: SUCCESS==='
    }
    $handoff = Join-Path $project 'L5_int8_pynqz2.gen/sources_1/bd/lenet5_int8/hw_handoff/lenet5_int8.hwh'
    $bitstream = Join-Path $project 'L5_int8_pynqz2.runs/impl_1/lenet5_int8_wrapper.bit'
    Copy-Item -LiteralPath $handoff -Destination (Join-Path $BuildRoot 'lenet5.hwh')
    Copy-Item -LiteralPath $bitstream -Destination (Join-Path $BuildRoot 'lenet5.bit')
    Get-FileHash -LiteralPath (Join-Path $BuildRoot 'lenet5.hwh'),(Join-Path $BuildRoot 'lenet5.bit') |
        Select-Object Path,Hash | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $BuildRoot 'overlay-hashes.json')
} finally {
    if ($null -ne $buildLock) { $buildLock.Dispose() }
    $env:LENET5_BOARD_REPO = $previousBoardRepo
    $env:LENET5_RESIDENT_WEIGHTS = $previousResident
    $env:LENET5_EXPORT_IP = $previousExport
    $env:LENET5_GLOBAL_SYNTHESIS = $previousGlobal
}
