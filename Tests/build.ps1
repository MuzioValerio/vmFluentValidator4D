# Build della suite di test FluentValidator con il compilatore a riga di comando.
# Niente msbuild, nessuna dipendenza dalla IDE.
#
#   .\build.ps1                    # Win32 (default)
#   .\build.ps1 -Platform Win64
#   .\build.ps1 -Platform Linux64 -LinuxSdk "$HOME\Documents\Embarcadero\Studio\SDKs\ubuntu24.04.sdk"
#
# Linux64 compila tutte le unit, ma per il link serve l'SDK Linux importato dalla
# IDE (Tools > Options > Deployment > SDK Manager): la sua cartella va passata con
# -LinuxSdk. L'eseguibile va poi copiato ed eseguito su una macchina Linux.
param(
  [ValidateSet('Win32', 'Win64', 'Linux64')][string]$Platform = 'Win32',
  [string]$LinuxSdk = ''
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$BDS = "C:\Program Files (x86)\Embarcadero\Studio\37.0"

# Compilatore, cartella lib e namespace di default dipendono dalla piattaforma.
$compiler   = @{ Win32 = 'dcc32.exe'; Win64 = 'dcc64.exe'; Linux64 = 'dcclinux64.exe' }[$Platform]
$libDir     = @{ Win32 = 'win32';     Win64 = 'win64';     Linux64 = 'linux64'        }[$Platform]
$namespaces = if ($Platform -eq 'Linux64') { 'System;Posix;Data' }
              else { 'System;System.Win;Winapi;Vcl;Data' }

$DCC = "$BDS\bin\$compiler"
$BRCC = "$BDS\bin\brcc32.exe"
$LIB = "$BDS\lib\$libDir\release"
$DUNITX = "$BDS\source\DUnitX"
$OUT = ".\$Platform\Debug"

New-Item -ItemType Directory -Force "$OUT\dcu" | Out-Null
# Il .res non e' sotto controllo di versione: si rigenera dal .rc.
if (-not (Test-Path ".\FluentValidatorTests.res")) {
  & $BRCC ".\FluentValidatorTests.rc" -fo".\FluentValidatorTests.res"
}

$sdkArgs = @()
if ($Platform -eq 'Linux64' -and $LinuxSdk) {
  $gcc = Get-ChildItem "$LinuxSdk\usr\lib\gcc\x86_64-linux-gnu" -Directory | Select-Object -Last 1
  if (-not $gcc) { throw "SDK Linux non valido: $LinuxSdk" }
  $sdkArgs = "--syslibroot:$LinuxSdk",
    "--libpath:$($gcc.FullName);$LinuxSdk\usr\lib\x86_64-linux-gnu;$LinuxSdk\lib\x86_64-linux-gnu;$LinuxSdk\lib64;$LIB"
}

& $DCC FluentValidatorTests.dpr -B --no-config `
  "-NS$namespaces" `
  "-U$LIB;$DUNITX;..\src;..\src\Validators" `
  "-I$LIB" "-R$LIB" "-O$LIB" `
  "-E$OUT" "-NU$OUT\dcu" `
  -DDEBUG -w- $sdkArgs
if ($LASTEXITCODE -ne 0) { throw "Build dei test per $Platform fallita (exit $LASTEXITCODE)" }
