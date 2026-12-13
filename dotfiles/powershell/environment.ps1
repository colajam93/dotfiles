# Preserve values supplied by the parent process or a previous private override.
$dotfilesDefaults = @{
    EDITOR = 'nvim'
    VISUAL = 'nvim'
    GHQ_ROOT = (Join-Path $HOME 'work/ghq')
    PIPENV_VENV_IN_PROJECT = '1'
    DOCKER_BUILDKIT = '1'
    DOTNET_CLI_TELEMETRY_OPTOUT = '1'
    SAM_CLI_TELEMETRY = '0'
    LESSCHARSET = 'utf-8'
    STARSHIP_CONFIG = (Join-Path (Split-Path $PSScriptRoot -Parent) 'shell/starship.toml')
}
foreach ($dotfilesName in $dotfilesDefaults.Keys) {
    if (-not (Test-Path "Env:$dotfilesName")) {
        Set-Item "Env:$dotfilesName" $dotfilesDefaults[$dotfilesName]
    }
}
Remove-Variable dotfilesDefaults, dotfilesName

if ($IsWindows) {
    Set-Alias -Name vim -Value nvim
    # External programs use console encodings independently of file cmdlets.
    $OutputEncoding = [Text.UTF8Encoding]::new($false)
    [Console]::InputEncoding = $OutputEncoding
    [Console]::OutputEncoding = $OutputEncoding
}
