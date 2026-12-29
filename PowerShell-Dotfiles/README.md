# PowerShell-Dotfiles

Portable Windows terminal customization.

## Included

- PowerShell profile
- Oh My Posh theme
- Fastfetch configuration and Eagle logo
- Windows Terminal customization manifest
- CMD startup configuration
- Clink settings
- Terminal backgrounds
- JetBrainsMono Nerd Font installation documentation

## Installation

Run PowerShell as your normal user and execute:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

The installer will be added after the configuration has been verified.

## Backup and restore

The repository will include backup, restore, and uninstall scripts.

## Font

JetBrainsMono Nerd Font Mono, from Nerd Fonts v3.5.1.

## Notes

The Windows Terminal settings fragment is a customization
manifest, not a replacement for the complete settings.json.
