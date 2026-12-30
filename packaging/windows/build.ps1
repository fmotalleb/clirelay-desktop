$ErrorActionPreference = 'Stop'
Push-Location "$PSScriptRoot\..\.."
try {
    $bundle = (Resolve-Path 'build\windows\x64\runner\Release').Path
    $version = (Get-Item "$bundle\clirelay_companion.exe").VersionInfo.ProductVersion
    if ($version -notmatch '^(\d+)\.(\d+)\.(\d+)(?:[-+].*)?$') {
        throw "Unexpected application version: $version"
    }
    # Windows Installer compares only the three numeric fields.
    $msiVersion = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
    $output = 'build\packages\clirelay-companion-windows-amd64.msi'
    New-Item -ItemType Directory -Force 'build\packages' | Out-Null
    wix build packaging\windows\companion.wxs -arch x64 -d "Version=$msiVersion" -bindpath "Bundle=$bundle" -pdbtype none -out $output
    if ($LASTEXITCODE) { throw 'WiX failed to build the MSI' }
    Get-FileHash $output -Algorithm SHA256
} finally {
    Pop-Location
}
