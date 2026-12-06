#Requires -Version 7.0
. (Join-Path $PSScriptRoot 'environment.ps1')
. (Join-Path $PSScriptRoot 'functions.ps1')

# Load machine-specific PATH and settings before initializing external tools.
if (Test-Path -LiteralPath (Join-Path $HOME '.shell/private.ps1') -PathType Leaf) {
    . (Join-Path $HOME '.shell/private.ps1')
}

# Console editing and prompts need an interactive terminal.
if ($Host.Name -eq 'ConsoleHost' -and -not [Console]::IsInputRedirected -and -not [Console]::IsOutputRedirected) {
    . (Join-Path $PSScriptRoot 'input.ps1')
    . (Join-Path $PSScriptRoot 'integrations.ps1')
}
