# ricing-win11

cool minimalistic wallpapers
https://minimalistic-wallpaper.demolab.com/

Columns = 140
Rows = 35

# PowerShell-Dotfiles

A personal Windows terminal configuration designed to make PowerShell and Command Prompt look cleaner, more modern, and easier to use.

The configuration uses:

- Catppuccin Mocha color scheme.
- JetBrainsMono Nerd Font Mono.
- Oh My Posh `tonybaloney` theme.
- Custom Eagle Fastfetch logo.
- Custom Windows Terminal backgrounds.

## Install the required applications

You can install most dependencies using `winget`.

### 1. Oh My Posh

A customizable prompt engine for PowerShell.

**Install using PowerShell:**

```powershell
winget install JanDeDobbeleer.OhMyPosh --source winget
```

- Official website: https://ohmyposh.dev/
- Windows installation guide: https://ohmyposh.dev/docs/installation/windows
- GitHub: https://github.com/JanDeDobbeleer/oh-my-posh

### 3. Fastfetch

Displays system information in the terminal.

**Install using PowerShell:**

```powershell
winget install fastfetch
```

- GitHub: https://github.com/fastfetch-cli/fastfetch
- Releases: https://github.com/fastfetch-cli/fastfetch/releases

### 2. JetBrainsMono Nerd Font

Required for displaying the icons and special characters used by the prompt.

**Download:**

https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip

```text
JetBrainsMono Nerd Font Mono
```

### 3. PowerShell 7 (Optional)

PowerShell 7 is recommended, but Windows PowerShell 5.1 is also supported by this project's profile.

**Install using PowerShell:**

```powershell
winget install --id Microsoft.PowerShell --source winget
```
## Repository structure

```text
PowerShell-Dotfiles/
│
├── install.ps1
├── README.md
├── .gitignore
│
├── PowerShell/
│   └── profile.ps1
│
├── CMD/
│   └── profile.cmd
│
├── Clink/
│   └── clink_settings
│
├── Fastfetch/
│   ├── config.jsonc
│   ├── eagle-logo.txt
│   └── profile-snippet.ps1
│
├── OhMyPosh/
│   └── themes/
│       └── tonybaloney.omp.json
│
├── Fonts/
│   ├── README.md
│   ├── OFL.txt
│   └── JetBrainsMono-README.md
│
└── WindowsTerminal/
    ├── settings.fragment.json
    └── backgrounds/
        ├── cloud.png
        └── hollowknight.png
```

## License and credits

This repository includes configuration files and assets for several open-source projects.

- Nerd Fonts: https://github.com/ryanoasis/nerd-fonts
- Oh My Posh: https://github.com/JanDeDobbeleer/oh-my-posh
- Fastfetch: https://github.com/fastfetch-cli/fastfetch
- Clink: https://github.com/chrisant996/clink
- Catppuccin: https://github.com/catppuccin/catppuccin

##IGNORE
Microsoft.PowerShell_profile.ps1
--------------------------------
oh-my-posh init pwsh --config 'tonybaloney' | Invoke-Expression

# Eagle Fastfetch startup
$eagleFastfetchRoot = 'C:\Users\shit\Documents\fastfetch-eagle'
$eagleFastfetchConfig = Join-Path $eagleFastfetchRoot 'config.jsonc'

if ((Get-Command fastfetch -ErrorAction SilentlyContinue) -and
    (Test-Path -LiteralPath $eagleFastfetchConfig)) {
    $env:FASTFETCH_EAGLE_ROOT = $eagleFastfetchRoot
    fastfetch --config $eagleFastfetchConfig
}


---

*Built for a cleaner and more personalized Windows terminal experience.*
