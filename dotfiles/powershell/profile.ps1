#Requires -Version 7.0
. (Join-Path $PSScriptRoot 'environment.ps1')
. (Join-Path $PSScriptRoot 'functions.ps1')

# Load machine-specific PATH and settings before initializing external tools.
$dotfilesPrivateProfile = Join-Path (Split-Path $PROFILE.CurrentUserAllHosts -Parent) 'private.ps1'
if (Test-Path -LiteralPath $dotfilesPrivateProfile -PathType Leaf) {
    . $dotfilesPrivateProfile
}
Remove-Variable dotfilesPrivateProfile

# Console editing and prompts need an interactive terminal.
if ($Host.Name -eq 'ConsoleHost' -and -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
    . (Join-Path $PSScriptRoot 'input.ps1')
    . (Join-Path $PSScriptRoot 'integrations.ps1')
}
