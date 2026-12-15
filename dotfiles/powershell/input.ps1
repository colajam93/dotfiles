# Loads the newest PSReadLine: the bundled one or a CurrentUser install.
Import-Module PSReadLine -ErrorAction Ignore
if (-not (Get-Module PSReadLine)) { return }
Set-PSReadLineOption -EditMode Emacs -BellStyle None -HistoryNoDuplicates -HistorySaveStyle SaveIncrementally -MaximumHistoryCount 50000
# Match zsh's WORDCHARS='' for ASCII punctuation, including path separators and '_'.
Set-PSReadLineOption -WordDelimiters ' !"#$%&''()*+,-./:;<=>?@[\]^_`{|}~'
Set-PSReadLineKeyHandler -Chord Ctrl+w -Function BackwardKillWord
Set-PSReadLineKeyHandler -Chord Tab -Function MenuComplete
Set-PSReadLineKeyHandler -Chord Shift+Tab -Function TabCompletePrevious
Set-PSReadLineKeyHandler -Chord Ctrl+RightArrow -Function ForwardWord
Set-PSReadLineKeyHandler -Chord Ctrl+LeftArrow -Function BackwardWord
Set-PSReadLineKeyHandler -Chord UpArrow -Function HistorySearchBackward
Set-PSReadLineKeyHandler -Chord DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Chord Ctrl+Delete -Function KillWord
Set-PSReadLineKeyHandler -Chord 'Ctrl+x,Ctrl+e' -Function ViEditVisually
