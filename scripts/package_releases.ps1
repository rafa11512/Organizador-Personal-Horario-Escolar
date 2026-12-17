param(
    [string]$Version = "2.0.0",
    [switch]$SkipAndroid,
    [switch]$SkipWindows
)

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $ProjectRoot

try {
    $DistDir = Join-Path $ProjectRoot "dist"
    New-Item -ItemType Directory -Force -Path $DistDir | Out-Null

    $GeneratedArtifacts = @()

    if (-not $SkipAndroid) {
        Write-Host "Compilando Android APK release..."
        flutter build apk --release
        if ($LASTEXITCODE -ne 0) {
            throw "Fallo flutter build apk --release"
        }

        $ApkSource = Join-Path $ProjectRoot "build\app\outputs\flutter-apk\app-release.apk"
        $ApkTarget = Join-Path $DistDir "OrganizadorHorario-v$Version-Android.apk"
        Copy-Item -Force $ApkSource $ApkTarget
        $GeneratedArtifacts += $ApkTarget
        Write-Host "APK generado: $ApkTarget"
    }

    if (-not $SkipWindows) {
        Write-Host "Compilando Windows desktop release..."
        flutter build windows --release
        if ($LASTEXITCODE -ne 0) {
            throw "Fallo flutter build windows --release (verifica que el Modo de desarrollador este activo en Windows)."
        }

        $WinReleaseDir = Join-Path $ProjectRoot "build\windows\x64\runner\Release"
        $WinZipTarget = Join-Path $DistDir "OrganizadorHorario-v$Version-Win64-Portable.zip"
        if (Test-Path $WinZipTarget) {
            Remove-Item -Force $WinZipTarget
        }
        $ItemsToZip = Get-ChildItem -Path $WinReleaseDir |
            Where-Object { $_.Name -notlike "horario.db*" } |
            ForEach-Object { $_.FullName }
        Compress-Archive -Path $ItemsToZip -DestinationPath $WinZipTarget -CompressionLevel Optimal
        $GeneratedArtifacts += $WinZipTarget
        Write-Host "Portable Windows generado: $WinZipTarget"
    }

    $ChecksumsFile = Join-Path $DistDir "SHA256SUMS.txt"
    $ExistingFiles = Get-ChildItem -Path $DistDir -File | Where-Object { $_.Name -ne "SHA256SUMS.txt" } | Sort-Object Name
    $Lines = foreach ($file in $ExistingFiles) {
        $hash = (Get-FileHash -Path $file.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $($file.Name)"
    }
    Set-Content -Path $ChecksumsFile -Value $Lines -Encoding UTF8
    Write-Host "Checksums SHA-256 actualizados en: $ChecksumsFile"
}
finally {
    Pop-Location
}
