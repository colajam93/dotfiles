function ghq-cd {
    [CmdletBinding()]
    param()
    if (-not (Get-Command ghq -ErrorAction Ignore) -or -not (Get-Command fzf -ErrorAction Ignore)) {
        Write-Warning 'ghq-cd requires ghq and fzf on PATH.'
        return
    }
    # Absolute paths also support multiple ghq roots.
    $repositories = @(ghq list --full-path)
    if ($LASTEXITCODE -ne 0 -or $repositories.Count -eq 0) { return }
    $selected = $repositories | fzf --no-multi --prompt='repository> '
    if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($selected)) {
        Set-Location -LiteralPath $selected
    }
}

function Set-DotfilesFuzzyLocation {
    if (-not (Get-Command fzf -ErrorAction Ignore)) { return }
    if ($PWD.Provider.Name -ne 'FileSystem') { return }
    # fzf 0.48+ walks directories without a shell-specific find command.
    $selected = fzf --walker=dir --walker-root=. --no-multi --prompt='directory> '
    if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($selected)) {
        Set-Location -LiteralPath $selected
    }
}
