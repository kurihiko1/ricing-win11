
# PowerShell-Dotfiles Installer
# Compatible with Windows PowerShell 5.1 and PowerShell 7+
# Creates backups before modifying existing configurations.

$ErrorActionPreference = "Stop"

$Repo = $PSScriptRoot
$Documents = [Environment]::GetFolderPath("MyDocuments")
$LocalData = $env:LOCALAPPDATA
$BackupRoot = Join-Path $Documents "PowerShell-Dotfiles-Install-Backups"
$InstallRoot = Join-Path $LocalData "PowerShell-Dotfiles"
$FastfetchRoot = Join-Path $Documents "fastfetch-eagle"
$CmdRoot = Join-Path $Documents "CMD"

$Stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$Backup = Join-Path $BackupRoot $Stamp

Write-Host "`nPowerShell-Dotfiles installer" -ForegroundColor Cyan
Write-Host "Repository: $Repo"

# Validate repository
$Required = @(
    "PowerShell\profile.ps1",
    "Fastfetch\config.jsonc",
    "Fastfetch\eagle-logo.txt",
    "CMD\profile.cmd",
    "Clink\clink_settings",
    "WindowsTerminal\backgrounds\cloud.png",
    "WindowsTerminal\backgrounds\hollowknight.png"
)

foreach ($File in $Required) {
    if (!(Test-Path (Join-Path $Repo $File))) {
        throw "Required repository file is missing: $File"
    }
}

# Create backup directory
New-Item $Backup -ItemType Directory -Force | Out-Null

function Save-Backup {
    param([string]$Path, [string]$Name)

    if (Test-Path -LiteralPath $Path) {
        $Destination = Join-Path $Backup $Name
        $Parent = Split-Path $Destination -Parent

        New-Item $Parent -ItemType Directory -Force | Out-Null
        Copy-Item -LiteralPath $Path -Destination $Destination -Recurse -Force

        Write-Host "Backed up: $Path" -ForegroundColor DarkGray
    }
}

# --------------------------------------------------
# 1. Install Fastfetch files
# --------------------------------------------------

Write-Host "`n[1/6] Installing Fastfetch..." -ForegroundColor Cyan

Save-Backup $FastfetchRoot "fastfetch-eagle"

New-Item $FastfetchRoot -ItemType Directory -Force | Out-Null

Copy-Item "$Repo\Fastfetch\config.jsonc" $FastfetchRoot -Force
Copy-Item "$Repo\Fastfetch\eagle-logo.txt" $FastfetchRoot -Force

# --------------------------------------------------
# 2. Install PowerShell profile integration
# --------------------------------------------------

Write-Host "`n[2/6] Configuring PowerShell..." -ForegroundColor Cyan

$ProfilePath = $PROFILE
$ProfileDirectory = Split-Path $ProfilePath -Parent

New-Item $ProfileDirectory -ItemType Directory -Force | Out-Null

Save-Backup $ProfilePath "PowerShell\original-profile.ps1"

$ProfileLink = ". '$Repo\PowerShell\profile.ps1'"

if (!(Test-Path $ProfilePath)) {
    New-Item $ProfilePath -ItemType File -Force | Out-Null
}

$CurrentProfile = Get-Content $ProfilePath -Raw

if ($CurrentProfile -notlike "*PowerShell-Dotfiles*") {
    Add-Content -LiteralPath $ProfilePath -Value "`r`n# PowerShell-Dotfiles`r`n$ProfileLink"
}

# --------------------------------------------------
# 3. Install CMD startup profile
# --------------------------------------------------

Write-Host "`n[3/6] Configuring CMD..." -ForegroundColor Cyan

New-Item $CmdRoot -ItemType Directory -Force | Out-Null

$CmdProfile = Join-Path $CmdRoot "profile.cmd"

Save-Backup $CmdProfile "CMD\original-profile.cmd"

Copy-Item "$Repo\CMD\profile.cmd" $CmdProfile -Force

# Preserve any existing CMD AutoRun command.
$AutoRunKey = "HKCU:\Software\Microsoft\Command Processor"
$ExistingAutoRun = $null

if (Test-Path $AutoRunKey) {
    $ExistingAutoRun = (Get-ItemProperty $AutoRunKey -Name AutoRun -ErrorAction SilentlyContinue).AutoRun
}

if ([string]::IsNullOrWhiteSpace($ExistingAutoRun)) {
    New-Item $AutoRunKey -Force | Out-Null
    New-ItemProperty -Path $AutoRunKey -Name AutoRun `
        -PropertyType String `
        -Value "`"%USERPROFILE%\Documents\CMD\profile.cmd`"" `
        -Force | Out-Null

    Write-Host "CMD AutoRun configured." -ForegroundColor Green
}
else {
    Write-Warning "An existing CMD AutoRun command was found. It was not overwritten."
    Write-Host "Existing AutoRun: $ExistingAutoRun"
    Write-Host "Your CMD profile was copied, but automatic startup needs manual configuration."
}

# --------------------------------------------------
# 4. Install Clink settings
# --------------------------------------------------

Write-Host "`n[4/6] Configuring Clink..." -ForegroundColor Cyan

$ClinkRoot = Join-Path $LocalData "clink"
$ClinkSettings = Join-Path $ClinkRoot "clink_settings"

New-Item $ClinkRoot -ItemType Directory -Force | Out-Null

Save-Backup $ClinkSettings "Clink\original-clink_settings"

Copy-Item "$Repo\Clink\clink_settings" $ClinkSettings -Force

Write-Host "Clink settings installed. Oh My Posh integration remains disabled." -ForegroundColor Green

# --------------------------------------------------
# 5. Install Windows Terminal assets and settings
# --------------------------------------------------

Write-Host "`n[5/6] Configuring Windows Terminal..." -ForegroundColor Cyan

$TerminalPackage = Join-Path $LocalData "Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState"
$TerminalSettings = Join-Path $TerminalPackage "settings.json"

$AssetRoot = Join-Path $InstallRoot "backgrounds"

New-Item $AssetRoot -ItemType Directory -Force | Out-Null

Copy-Item "$Repo\WindowsTerminal\backgrounds\*.png" $AssetRoot -Force

if (Test-Path $TerminalSettings) {
    Save-Backup $TerminalSettings "WindowsTerminal\settings.json"

    try {
        $Settings = Get-Content $TerminalSettings -Raw | ConvertFrom-Json

        # Update global defaults without replacing other settings.
        if ($null -eq $Settings.profiles.defaults) {
            $Settings.profiles | Add-Member -MemberType NoteProperty `
                -Name defaults -Value ([PSCustomObject]@{}) -Force
        }

        $Defaults = $Settings.profiles.defaults

        $Defaults | Add-Member -MemberType NoteProperty `
            -Name font -Value ([PSCustomObject]@{}) -Force

        $Defaults.font | Add-Member -MemberType NoteProperty `
            -Name face -Value "JetBrainsMono Nerd Font Mono" -Force

        $Defaults | Add-Member -MemberType NoteProperty `
            -Name colorScheme -Value "Catppuccin Mocha" -Force

        $Defaults | Add-Member -MemberType NoteProperty `
            -Name opacity -Value 31 -Force

        $Defaults | Add-Member -MemberType NoteProperty `
            -Name useAcrylic -Value $true -Force

        # Update only the two profiles we customize.
        foreach ($Profile in $Settings.profiles.list) {
            if ($Profile.name -eq "Windows PowerShell") {
                $Profile | Add-Member NoteProperty fontSize 11 -Force
                $Profile | Add-Member NoteProperty backgroundImage `
                    (Join-Path $AssetRoot "hollowknight.png") -Force
                $Profile | Add-Member NoteProperty backgroundImageOpacity 0.3 -Force
                $Profile | Add-Member NoteProperty backgroundImageStretchMode "uniform" -Force
            }

            if ($Profile.name -eq "Command Prompt") {
                $Profile | Add-Member NoteProperty fontSize 11 -Force
                $Profile | Add-Member NoteProperty backgroundImage `
                    (Join-Path $AssetRoot "cloud.png") -Force
                $Profile | Add-Member NoteProperty backgroundImageOpacity 0.3 -Force
                $Profile | Add-Member NoteProperty backgroundImageStretchMode "uniform" -Force
                $Profile | Add-Member NoteProperty colorScheme "Catppuccin Mocha" -Force
            }
        }

        $Settings |
            ConvertTo-Json -Depth 100 |
            Set-Content -LiteralPath $TerminalSettings -Encoding UTF8

        Write-Host "Windows Terminal settings updated." -ForegroundColor Green
    }
    catch {
        Write-Warning "Windows Terminal settings could not be updated."
        Write-Warning "Your original settings backup is available at $Backup"
        Write-Warning $_
    }
}
else {
    Write-Warning "Windows Terminal settings.json was not found. Assets were installed only."
}

# --------------------------------------------------
# 6. Check required applications
# --------------------------------------------------

Write-Host "`n[6/6] Checking applications..." -ForegroundColor Cyan

$Commands = @("oh-my-posh", "fastfetch", "clink")

foreach ($Command in $Commands) {
    if (Get-Command $Command -ErrorAction SilentlyContinue) {
        Write-Host "$Command is available." -ForegroundColor Green
    }
    else {
        Write-Warning "$Command is not installed or is not in PATH."
    }
}

Write-Host "`nInstallation finished." -ForegroundColor Green
Write-Host "Backup location: $Backup" -ForegroundColor Cyan
Write-Host "Installed assets: $InstallRoot"
Write-Host "Restart your terminal to test the configuration."
