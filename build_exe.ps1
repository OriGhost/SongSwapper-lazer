$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$ffmpegDir = Join-Path $root "ffmpeg_bin"
if (-not (Test-Path (Join-Path $ffmpegDir "ffmpeg.exe")) -or -not (Test-Path (Join-Path $ffmpegDir "ffprobe.exe"))) {
    New-Item -ItemType Directory -Force -Path ".\vendor" | Out-Null
    $zip = ".\vendor\ffmpeg-release-essentials.zip"
    if (-not (Test-Path $zip)) {
        curl.exe -L --retry 5 --retry-delay 3 -o $zip "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip"
    }

    $extractDir = ".\vendor\ffmpeg_extract"
    if (Test-Path $extractDir) {
        Remove-Item -LiteralPath $extractDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $extractDir | Out-Null
    tar -xf $zip -C $extractDir ffmpeg-8.1.1-essentials_build/bin/ffmpeg.exe ffmpeg-8.1.1-essentials_build/bin/ffprobe.exe

    New-Item -ItemType Directory -Force -Path $ffmpegDir | Out-Null
    Move-Item -LiteralPath "$extractDir\ffmpeg-8.1.1-essentials_build\bin\ffmpeg.exe" -Destination "$ffmpegDir\ffmpeg.exe" -Force
    Move-Item -LiteralPath "$extractDir\ffmpeg-8.1.1-essentials_build\bin\ffprobe.exe" -Destination "$ffmpegDir\ffprobe.exe" -Force
    Remove-Item -LiteralPath $extractDir -Recurse -Force
}

if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
    python -m venv .venv
}

.\.venv\Scripts\python.exe -m pip install --upgrade pip pyinstaller -r requirements.txt
.\.venv\Scripts\pyinstaller.exe --clean .\SongSwapper-lazer.spec

Write-Host "Built dist\SongSwapper-lazer.exe"
