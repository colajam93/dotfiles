# PowerShell 7

Install PowerShell 7 and Windows versions of nvim, Starship, ghq and fzf
(0.48 or newer) on PATH. Install the PowerShell modules:

```powershell
Install-Module PSFzf, posh-git -Scope CurrentUser
```

PSReadLine ships with PowerShell 7; install it separately only to get a newer
version.

Run from a Windows checkout using PowerShell 7:

```powershell
./dotfiles/powershell/install.ps1 -WhatIf
./dotfiles/powershell/install.ps1
```

Restart PowerShell after installation. If a profile already exists, use
`-Force` to back it up and replace it. After moving the checkout, run the
installer again with `-Force`.
