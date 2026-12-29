$ErrorActionPreference = 'Stop'

$version = '0.13.0'

$url64         = "https://github.com/cloudcertainty/costlike-app-download/releases/download/v$version/CostLike-$version-x64-setup.exe"
$checksum64    = 'c9ef9f616573e40d704d5ac48dfd73b7c98529b99fa069cbd10ad8ab7221e834'
$urlArm64      = "https://github.com/cloudcertainty/costlike-app-download/releases/download/v$version/CostLike-$version-arm64-setup.exe"
$checksumArm64 = '51054874e23c570f4aa7b54cf1fb980ccc37b230afd6a0b79005efcb2e5a9e25'

# The x64 and ARM64 builds are separate (the main process is compiled to CPU-specific
# bytecode). Read the machine-level value: an emulated x64 shell on ARM64 reports AMD64
# in its own environment.
if ([Environment]::GetEnvironmentVariable('PROCESSOR_ARCHITECTURE', 'Machine') -eq 'ARM64') {
  Write-Host 'ARM64 Windows detected, installing the native ARM64 build.'
  $url64      = $urlArm64
  $checksum64 = $checksumArm64
}

# electron-builder's NSIS installer: /S is silent, /allusers or /currentuser picks the
# install mode that would otherwise be asked on the first page.
$pp = Get-PackageParameters
$installMode = if ($pp['CurrentUser']) { '/currentuser' } else { '/allusers' }

$packageArgs = @{
  packageName    = $env:ChocolateyPackageName
  fileType       = 'exe'
  url64bit       = $url64
  checksum64     = $checksum64
  checksumType64 = 'sha256'
  softwareName   = 'CostLike*'
  silentArgs     = "/S $installMode"
  validExitCodes = @(0)
}

Install-ChocolateyPackage @packageArgs

# Remembered for the uninstall, so it removes this install and not a separate per-user
# copy someone installed by hand.
$toolsDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Content -Path (Join-Path $toolsDir 'install-mode.txt') -Value $installMode
