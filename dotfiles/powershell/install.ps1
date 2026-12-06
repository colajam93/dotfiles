#Requires -Version 7.0
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ProfilePath = $PROFILE.CurrentUserAllHosts,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'
$target = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ProfilePath)
$source = Join-Path $PSScriptRoot 'profile.ps1'
$template = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'entrypoint.ps1'))
$content = $template.Replace('__DOTFILES_PROFILE__', $source.Replace("'", "''"))

$item = Get-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
if ($null -ne $item) {
    if ($item.PSIsContainer -or $item.LinkType) {
        throw "Profile is a directory or link; resolve it before installing: $target"
    }
    if ([IO.File]::ReadAllText($target) -ceq $content) {
        Write-Output "Profile already installed: $target"
        return
    }
    if (-not $Force) {
        throw "Profile already exists: $target. Use -Force to back it up and replace it."
    }
}

if ($PSCmdlet.ShouldProcess($target, 'Install dotfiles PowerShell entrypoint (back up any existing file)')) {
    [IO.Directory]::CreateDirectory((Split-Path $target -Parent)) | Out-Null
    if (Test-Path -LiteralPath $target) {
        $backup = "$target.bak.$([guid]::NewGuid().ToString('N'))"
        Copy-Item -LiteralPath $target -Destination $backup
        Write-Output "Backup: $backup"
    }
    [IO.File]::WriteAllText($target, $content, [Text.UTF8Encoding]::new($false))
    Write-Output "Installed: $target"
}
