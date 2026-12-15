<#
.SYNOPSIS
  Build the Windows app + CLI (debug by default; -Release for an optimized build).

.DESCRIPTION
  Outputs go to target\windows\<profile>\ (craft-anything.exe, craft-anything-cli.exe).

  Extra param -Target: cross-compile for another Windows target
  (x86_64-pc-windows-msvc, i686-pc-windows-msvc, aarch64-pc-windows-msvc).
  The MSVC toolchain + Windows SDK are required either way.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\build-windows.ps1
  powershell -ExecutionPolicy Bypass -File .\build-windows.ps1 -Release
  powershell -ExecutionPolicy Bypass -File .\build-windows.ps1 -Release -Run

.NOTES
  For the signed MSI / portable ZIP release, use packaging/windows/package.ps1 instead.
#>
param(
  [switch] $Release,
  [switch] $Run,
  [string] $Target = ''
)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$Profile = if ($Release) { 'release' } else { 'debug' }
$env:CARGO_TARGET_DIR = (Join-Path $PSScriptRoot 'target\windows')
$env:CARGO_INCREMENTAL = '0'
$env:CARGO_PROFILE_DEV_DEBUG = '0'

# Static CRT: no VC++ redistributable needed to run the result.
if ($Target) {
  $flagVar = 'CARGO_TARGET_' + ($Target.ToUpper() -replace '-', '_') + '_RUSTFLAGS'
  [Environment]::SetEnvironmentVariable($flagVar, '-C target-feature=+crt-static')
}

$args = @('build', '-p', 'craft-anything', '-p', 'craft-anything-cli', '--frozen')
if ($Release) { $args += '--release' }
if ($Target)  { $args += @('--target', $Target) }

Write-Output "==> cargo $($args -join ' ')"
& cargo @args
if ($LASTEXITCODE -ne 0) { throw "cargo build failed with exit code $LASTEXITCODE" }

$BinDir = Join-Path $env:CARGO_TARGET_DIR $Profile
if ($Target) { $BinDir = Join-Path $BinDir $Target }
$Bin = Join-Path $BinDir 'craft-anything.exe'
$Cli = Join-Path $BinDir 'craft-anything-cli.exe'
Get-Item $Bin, $Cli | Format-Table Name, Length
Write-Output "app: $Bin"
Write-Output "cli: $Cli"
& $Cli --version

if ($Run) {
  Write-Output "==> launching $Bin"
  & $Bin
}
