# Oh My Posh
if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "tonybaloney" | Invoke-Expression
}

# Eagle Fastfetch startup
$eagleFastfetchRoot = Join-Path $env:USERPROFILE "Documents\fastfetch-eagle"
$eagleFastfetchConfig = Join-Path $eagleFastfetchRoot "config.jsonc"

if ((Get-Command fastfetch -ErrorAction SilentlyContinue) -and
    (Test-Path -LiteralPath $eagleFastfetchConfig)) {
    $env:FASTFETCH_EAGLE_ROOT = $eagleFastfetchRoot
    fastfetch --config $eagleFastfetchConfig
}
