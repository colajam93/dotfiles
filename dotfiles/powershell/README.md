# PowerShell 7

Run from a Windows checkout using PowerShell 7:

```powershell
./dotfiles/powershell/install.ps1 -WhatIf
./dotfiles/powershell/install.ps1
```

The installer copies a generated entrypoint to `$PROFILE.CurrentUserAllHosts`.
It dot-sources this checkout, so repository edits apply in the next session.
An identical entrypoint is left untouched. Existing files require `-Force`,
which saves a `.bak.<id>` copy first. Links and directories are never replaced.
After moving the checkout, run the installer again with `-Force`.
The existing Bash installer continues to handle Unix configurations only.

Install Windows versions of nvim, Starship, ghq and fzf (0.48 or newer) on PATH.
Install the PowerShell modules separately:

```powershell
Install-Module PSReadLine, PSFzf -Scope CurrentUser
Install-Module posh-git -Scope CurrentUser # optional Git completion
```

Restart PowerShell after installing modules. Missing optional tools are skipped;
without PSFzf, Ctrl+R retains PSReadLine's standard history search.
mise is activated when available. Starship uses `../shell/starship.toml`.
No packages are installed and no execution policies are changed by the installer.

| Key | Action |
| --- | --- |
| Ctrl+R | PSFzf persistent history search; replace input without executing |
| Ctrl+T | PSFzf path selection |
| Ctrl+O | fzf directory selection; preserve input without executing |
| Ctrl+] | ghq repository selection; preserve input without executing |
| Up / Down | Search history by the current input prefix |
| Tab / Shift+Tab | Menu completion / previous completion |
| Ctrl+X, Ctrl+E | Edit input in nvim |

PSFzf handles history deduplication and multiline records. PSReadLine's
`HistoryNoDuplicates` affects recall; it does not clean the history file.
History remains separate from zsh. Terminal title and directory notifications
are intentionally omitted.

Machine-specific settings belong in `private.ps1` beside
`$PROFILE.CurrentUserAllHosts`, normally `Documents/PowerShell/private.ps1`.
Resolve its location with
`Join-Path (Split-Path $PROFILE.CurrentUserAllHosts -Parent) 'private.ps1'`
to account for redirected Documents folders. This file lives outside the
checkout, so no `.gitignore` entry is needed. It is loaded after environment
defaults and before interactive bindings and integrations. For example:

```powershell
$env:GHQ_ROOT = 'D:\work\ghq'
$env:PATH = 'D:\tools\bin' + [IO.Path]::PathSeparator + $env:PATH
```

Use Windows paths and Windows tools here. WSL keeps its own zsh settings and
tools; invoke `wsl.exe` explicitly for Linux work.
