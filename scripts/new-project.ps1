<#
.SYNOPSIS
  Scaffold a new Roblox game project (Rojo layout) from the roblox-forge templates.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File new-project.ps1 -Path "D:\Games\MyGame" -Name "MyGame"
#>
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$Name = (Split-Path $Path -Leaf),
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$Skill = Split-Path $PSScriptRoot -Parent
$T = Join-Path $Skill "templates"

if ((Test-Path $Path) -and (Get-ChildItem $Path -Force | Select-Object -First 1) -and -not $Force) {
    throw "$Path is not empty. Use -Force to scaffold into it anyway (existing files are kept)."
}

function Copy-Template($from, $to) {
    $dest = Join-Path $Path $to
    New-Item -ItemType Directory -Force (Split-Path $dest -Parent) | Out-Null
    if (Test-Path $dest) { Write-Host "  keep  $to (exists)"; return }
    Copy-Item (Join-Path $T $from) $dest
    Write-Host "  add   $to"
}

Write-Host "Scaffolding '$Name' in $Path"
New-Item -ItemType Directory -Force $Path | Out-Null

# Project config
Copy-Template "project\default.project.json" "default.project.json"
Copy-Template "project\rokit.toml"           "rokit.toml"
Copy-Template "project\wally.toml"           "wally.toml"
Copy-Template "project\selene.toml"          "selene.toml"
Copy-Template "project\stylua.toml"          "stylua.toml"
Copy-Template "project\gitignore.txt"        ".gitignore"
Copy-Template "GAME.md"                      "GAME.md"

# Shared (ReplicatedStorage.Shared)
Copy-Template "bootstrap\Loader.luau"        "src\shared\Loader.luau"
Copy-Template "Net.luau"                     "src\shared\Net.luau"
Copy-Template "RateLimiter.luau"             "src\shared\RateLimiter.luau"
Copy-Template "Format.luau"                  "src\shared\Util\Format.luau"
New-Item -ItemType Directory -Force (Join-Path $Path "src\shared\Config") | Out-Null

# Server (ServerScriptService)
Copy-Template "bootstrap\Main.server.luau"   "src\server\Main.server.luau"
Copy-Template "PlayerData.luau"              "src\server\Services\PlayerData.luau"
Copy-Template "Receipts.luau"                "src\server\Services\Receipts.luau"
Copy-Template "ExampleShopService.luau"      "src\server\Services\ShopService.luau"
New-Item -ItemType Directory -Force (Join-Path $Path "src\server\Services\Vendor") | Out-Null

# Client (StarterPlayerScripts)
Copy-Template "bootstrap\Main.client.luau"   "src\client\Main.client.luau"
New-Item -ItemType Directory -Force (Join-Path $Path "src\client\Controllers") | Out-Null

# Name the Rojo project and Wally package
# (written without a BOM: Windows PowerShell's utf8 adds one, which breaks JSON/TOML parsers)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$proj = Join-Path $Path "default.project.json"
$json = (Get-Content $proj -Raw) -replace '"name": "game"', ('"name": "' + ($Name -replace '"', '') + '"')
[System.IO.File]::WriteAllText($proj, $json, $utf8NoBom)
$wally = Join-Path $Path "wally.toml"
$slug = ($Name.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
$toml = (Get-Content $wally -Raw) -replace 'you/game', ("you/" + $slug)
[System.IO.File]::WriteAllText($wally, $toml, $utf8NoBom)

$vendor = Join-Path $Path "src\server\Services\Vendor\ProfileStore.luau"
if (-not (Test-Path $vendor)) {
    Write-Host ""
    Write-Host "NEXT: add ProfileStore (single file) to src\server\Services\Vendor\ProfileStore.luau"
    Write-Host "      from https://github.com/MadStudioRoblox/ProfileStore (ProfileStore.luau). Read it before adding it."
}
Write-Host ""
Write-Host "Then run in $Path :  rokit install ; wally install ; rojo serve"
Write-Host "Done."
