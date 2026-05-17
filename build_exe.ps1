$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

if (-not (Test-Path ".\.venv\Scripts\python.exe")) {
    python -m venv .venv
}

.\.venv\Scripts\python.exe -m pip install --upgrade pip pyinstaller -r requirements.txt
.\.venv\Scripts\pyinstaller.exe --clean .\SongSwapper-lazer.spec

Write-Host "Built dist\SongSwapper-lazer.exe"
