if (Get-Command mise -CommandType Application -ErrorAction Ignore) {
    mise activate pwsh | Out-String | Invoke-Expression
}

if ((Get-Command git -ErrorAction Ignore) -and (Get-Module -ListAvailable posh-git)) {
    Import-Module posh-git
    $GitPromptSettings.EnablePromptStatus = $false
}

if (Get-Module PSReadLine) {
    if ((Get-Command fzf -ErrorAction Ignore) -and (Get-Module -ListAvailable PSFzf)) {
        # Delegate history parsing, deduplication and line replacement to PSFzf.
        # Disable its directory handler: it accepts the current input line.
        Import-Module PSFzf -ArgumentList 'Ctrl+t', 'Ctrl+r', '', ''
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    }
    if (Get-Command fzf -ErrorAction Ignore) {
        Set-PSReadLineKeyHandler -Chord Ctrl+o -ScriptBlock {
            Set-DotfilesFuzzyLocation
            [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
        }
        if (Get-Command ghq -ErrorAction Ignore) {
            Set-PSReadLineKeyHandler -Chord 'Ctrl+]' -ScriptBlock {
                ghq-cd
                [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
            }
        }
    }
}

if (Get-Command starship -CommandType Application -ErrorAction Ignore) {
    starship init powershell | Out-String | Invoke-Expression
}
