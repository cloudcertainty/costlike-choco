$ErrorActionPreference = 'Stop'

$version = '0.12.0'

$url64         = "https://github.com/cloudcertainty/costlike-app-download/releases/download/v$version/CostLike-$version-x64-setup.exe"
$checksum64    = '7a40ca49f8f3b65ad31ccfdd9c2c28a69b46712cd57b58e4a9cedf2773dd5eb0'
$urlArm64      = "https://github.com/cloudcertainty/costlike-app-download/releases/download/v$version/CostLike-$version-arm64-setup.exe"
$checksumArm64 = 'ab1a96649da9807dd3b34af7dd04d7e8f15dd7855d9f00235e8da2eab1ed7953'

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
