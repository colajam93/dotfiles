# Heavy tools load lazily or from cache to keep startup fast.

# Faster than Get-Module -ListAvailable, which parses every manifest.
function Test-DotfilesModule([string]$Name) {
    foreach ($root in $env:PSModulePath -split [IO.Path]::PathSeparator) {
        if ($root -and (Test-Path -LiteralPath (Join-Path $root $Name) -PathType Container)) { return $true }
    }
    $false
}

function Test-DotfilesCommand([string]$Name) {
    [bool](Get-Command $Name -CommandType Application -ErrorAction Ignore)
}

# mise: its output embeds PATH, so activate on first idle instead of caching.
# A script block made here is bound to the global scope, unlike the event action.
if (Test-DotfilesCommand mise) {
    $dotfilesActivateMise = {
        $dotfilesPrompt = $function:prompt
        mise activate pwsh | Out-String | Invoke-Expression
        # Drop mise's prompt hook so hook-env runs only on directory changes.
        $function:prompt = $dotfilesPrompt
        Remove-Variable dotfilesPrompt, dotfilesActivateMise -Scope Global
    }
    $null = Register-EngineEvent -SourceIdentifier PowerShell.OnIdle -MaxTriggerCount 1 -Action {
        . $global:dotfilesActivateMise
    }
}

# posh-git: import on the first git completion; the import replaces this completer.
if ((Test-DotfilesCommand git) -and (Test-DotfilesModule posh-git)) {
    Register-ArgumentCompleter -Native -CommandName git -ScriptBlock {
        param($wordToComplete, $commandAst, $cursorPosition)
        Import-Module posh-git -Global -ErrorAction Ignore
        if (-not (Get-Command Expand-GitCommand -ErrorAction Ignore)) { return }
        $global:GitPromptSettings.EnablePromptStatus = $false
        # Pad as posh-git's own completer does.
        $padLength = $cursorPosition - $commandAst.Extent.StartOffset
        Expand-GitCommand $commandAst.ToString().PadRight($padLength, ' ').Substring(0, $padLength)
    }
}

if ((Get-Module PSReadLine) -and (Test-DotfilesCommand fzf)) {
    # PSFzf: import on the first Ctrl+T/Ctrl+R; the import rebinds both chords.
    if (Test-DotfilesModule PSFzf) {
        function Import-DotfilesPSFzf {
            if (Get-Module PSFzf) { return }
            # Skip PSFzf's directory handler: it accepts the current input line.
            Import-Module PSFzf -Global -ArgumentList 'Ctrl+t', 'Ctrl+r', '', ''
            Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
        }
        Set-PSReadLineKeyHandler -Chord Ctrl+t -ScriptBlock {
            Import-DotfilesPSFzf
            Invoke-FzfPsReadlineHandlerProvider
        }
        Set-PSReadLineKeyHandler -Chord Ctrl+r -ScriptBlock {
            Import-DotfilesPSFzf
            Invoke-FzfPsReadlineHandlerHistory
        }
    }
    Set-PSReadLineKeyHandler -Chord Ctrl+o -ScriptBlock {
        Set-DotfilesFuzzyLocation
        [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
    }
    if (Test-DotfilesCommand ghq) {
        Set-PSReadLineKeyHandler -Chord 'Ctrl+]' -ScriptBlock {
            ghq-cd
            [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
        }
    }
}

# Like zsh's idle title: user@host:path, with $HOME shortened to ~.
function Set-DotfilesTerminalTitle {
    $path = $PWD.Path
    if ($path -eq $HOME -or $path.StartsWith("$HOME\", [StringComparison]::OrdinalIgnoreCase)) {
        $path = '~' + $path.Substring($HOME.Length).Replace('\', '/')
    }
    $Host.UI.RawUI.WindowTitle = "$env:USERNAME@$([Environment]::MachineName):$path"
}

# Returns a cached Starship init script with the continuation prompt inlined,
# saving three starship launches. Rebuilt when starship, its config or this file changes.
function Get-DotfilesStarshipInit([string]$Executable) {
    $cache = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'dotfiles/powershell/starship-init.ps1'
    $cacheItem = Get-Item -LiteralPath $cache -ErrorAction Ignore
    $inputs = @($Executable, $env:STARSHIP_CONFIG, $PSCommandPath) | Where-Object { $_ } | Get-Item -ErrorAction Ignore
    if ($cacheItem -and -not ($inputs | Where-Object LastWriteTimeUtc -gt $cacheItem.LastWriteTimeUtc)) { return $cache }

    $script = & $Executable init powershell --print-full-init | Out-String
    $call = [regex]::Match($script, 'Invoke-Native -Executable ''[^'']*'' -Arguments @\(\s*"prompt",\s*"--continuation"\s*\)')
    if ($call.Success) {
        # Read stdout raw, as Invoke-Native does.
        $env:STARSHIP_SHELL = 'pwsh'
        $startInfo = [Diagnostics.ProcessStartInfo]::new($Executable)
        'prompt', '--continuation' | ForEach-Object { $startInfo.ArgumentList.Add($_) }
        $startInfo.RedirectStandardOutput = $true
        $startInfo.StandardOutputEncoding = [Text.Encoding]::UTF8
        $process = [Diagnostics.Process]::Start($startInfo)
        $continuation = $process.StandardOutput.ReadToEnd()
        $process.WaitForExit()
        $script = $script.Remove($call.Index, $call.Length).Insert($call.Index, "'$($continuation.Replace("'", "''"))'")
    }
    $null = New-Item -ItemType Directory -Force -Path (Split-Path $cache -Parent)
    Set-Content -LiteralPath $cache -Value $script -Encoding utf8 -NoNewline
    $cache
}

$dotfilesStarship = Get-Command starship -CommandType Application -ErrorAction Ignore | Select-Object -First 1
if ($dotfilesStarship) {
    # Starship calls this after saving $? and $LASTEXITCODE.
    function Invoke-Starship-PreCommand { Set-DotfilesTerminalTitle }
    . (Get-DotfilesStarshipInit $dotfilesStarship.Source)
} else {
    $dotfilesPromptWithoutTitle = $function:prompt
    function prompt {
        Set-DotfilesTerminalTitle
        & $dotfilesPromptWithoutTitle
    }
}
Remove-Variable dotfilesStarship
