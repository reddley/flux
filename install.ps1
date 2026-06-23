# flux installer for Windows (native, via psmux + Git Bash).
# Run from the cloned repo in PowerShell:   ./install.ps1
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
Write-Host "flux installer (Windows)"
Write-Host "  repo: $repo"

# 1) Git Bash (required - it runs the bash launcher and the agents' tools) -----
$bash = (Get-Command bash.exe -ErrorAction SilentlyContinue).Source
if (-not $bash) {
    foreach ($p in @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")) {
        if (Test-Path $p) { $bash = $p; break }
    }
}
if (-not $bash) {
    Write-Host "  ! Git Bash not found. Install Git for Windows, then re-run:" -ForegroundColor Yellow
    Write-Host "      winget install Git.Git      (or)   scoop install git"
    return
}
Write-Host "  git-bash: $bash"

# 2) psmux (the Windows-native tmux) ------------------------------------------
# psmux reports itself as "tmux <ver>", so detect by its shim, not the version string.
$psmuxCmd = (Get-Command psmux -ErrorAction SilentlyContinue) ; if (-not $psmuxCmd) { $psmuxCmd = (Get-Command tmux -ErrorAction SilentlyContinue) }
if (-not $psmuxCmd) {
    Write-Host "  ! psmux not found (needed for native Windows mode)." -ForegroundColor Yellow
    Write-Host "      scoop install psmux        (or)   winget install psmux"
    Write-Host "    Tested against psmux v3.3.6. (Installing files anyway; install psmux before launching.)"
} else {
    $v = ''; try { $v = (& tmux -V 2>$null) } catch {}
    Write-Host "  psmux: $($psmuxCmd.Source) ($v)"
}

# 3) Install files into the Git-Bash HOME (~/.flux) by reusing install.sh ------
$repoUnix = ($repo -replace '\\','/')
$name = (Read-Host "What should the agents call you? (Enter to decide later)")
$name = ($name -replace '[^\w.\-]', '')
$envp = ''
if ($name) { $envp = "FLUX_SETUP_NAME='$name' " }
Write-Host "  installing into Git-Bash ~/.flux ..."
& $bash -lc "${envp}cd '$repoUnix' && ./install.sh"

# 4) Add the smart 'flux' function to your PowerShell profile ------------------
$block = Get-Content -Raw (Join-Path $repo 'flux.ps1')
if (!(Test-Path $PROFILE)) { New-Item -ItemType File -Force -Path $PROFILE | Out-Null }
$cur = (Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue)
if ($cur -match '# === flux ===') {
    $lines = @(); $skip = $false
    foreach ($l in (Get-Content $PROFILE)) {
        if ($l -match '^# === flux')  { $skip = $true;  continue }
        if ($l -match '^# === /flux') { $skip = $false; continue }
        if (-not $skip) { $lines += $l }
    }
    Set-Content -Path $PROFILE -Value $lines -Encoding UTF8
}
Add-Content -Path $PROFILE -Value $block -Encoding UTF8
Write-Host "  added 'flux' to $PROFILE"

# 5) Ensure WindowsApps is on PATH (so Scoop/Store aliases like psmux resolve) -
$wa = "$env:LOCALAPPDATA\Microsoft\WindowsApps"
$u  = [Environment]::GetEnvironmentVariable('Path','User')
if (($u -split ';') -notcontains $wa) {
    [Environment]::SetEnvironmentVariable('Path', ($u.TrimEnd(';') + ';' + $wa), 'User')
    Write-Host "  restored $wa to user PATH"
}

Write-Host ""
Write-Host "Done. Open a NEW PowerShell window, then:" -ForegroundColor Green
Write-Host "    flux --chat"
Write-Host "    flux --persona droids --chat        (F8 toggles chat <-> transcripts)"
Write-Host "WSL users: run ./install.sh inside your distro for the WSL backend."
