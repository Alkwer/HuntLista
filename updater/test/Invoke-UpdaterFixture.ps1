param([string]$FixtureDirectory, [ValidateSet('valid', 'invalid', 'wrong-folder')][string]$Mode)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
function Clear-Host {}
function Test-Path {
    param([string]$LiteralPath, [string]$PathType)
    if ($LiteralPath -ine $FixtureDirectory -and -not $LiteralPath.StartsWith($FixtureDirectory + '\', [StringComparison]::OrdinalIgnoreCase)) {
        return $false
    }
    return Microsoft.PowerShell.Management\Test-Path @PSBoundParameters
}
function Read-Host {
    if ($Mode -eq 'wrong-folder') { return (Join-Path $FixtureDirectory 'gui-path[1]') }
    return ''
}
function Invoke-WebRequest {
    param($Uri, [switch]$UseBasicParsing, $TimeoutSec, $OutFile, $ErrorAction)
    if ($Mode -eq 'wrong-folder') { throw 'Unexpected download for a folder without HuntLista.toc' }
    if ($Mode -eq 'invalid') {
        [System.IO.File]::WriteAllText($OutFile, 'HuntLista_Data = {')
    } else {
        [System.IO.File]::WriteAllBytes($OutFile, [System.IO.File]::ReadAllBytes((Join-Path $FixtureDirectory 'valid.lua')))
    }
}
. (Join-Path $FixtureDirectory 'Update-HuntLista.ps1')
exit $LASTEXITCODE
