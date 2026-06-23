# === flux ===================================================================
# Smart launcher for Windows. Prefers NATIVE (psmux + Git Bash); falls back to WSL.
#   flux                      flux --chat               flux --persona droids --chat
#   flux kill                 flux --persona list       flux me <name>
# Force a backend:   $env:FLUX_BACKEND = 'native'   (or)   'wsl'
# Pin a WSL distro:  $env:FLUX_WSL_DISTRO = 'Ubuntu-22.04'
function flux {
    $env:WSL_UTF8 = '1'   # make 'wsl -l -q' emit UTF-8 (otherwise UTF-16 garbles names)

    $bash = (Get-Command bash.exe -ErrorAction SilentlyContinue).Source
    if (-not $bash) {
        foreach ($p in @("$env:ProgramFiles\Git\bin\bash.exe", "${env:ProgramFiles(x86)}\Git\bin\bash.exe", "$env:LOCALAPPDATA\Programs\Git\bin\bash.exe")) {
            if (Test-Path $p) { $bash = $p; break }
        }
    }
    # Any tmux on Windows IS psmux; detect by its own shim rather than the version string.
    $hasPsmux = [bool]((Get-Command psmux -ErrorAction SilentlyContinue) -or (Get-Command tmux -ErrorAction SilentlyContinue))

    $backend = $env:FLUX_BACKEND
    if (-not $backend) {
        if ($hasPsmux -and $bash) { $backend = 'native' }
        elseif (Get-Command wsl.exe -ErrorAction SilentlyContinue) { $backend = 'wsl' }
        else { Write-Host "flux: no backend. Install psmux + Git Bash (native), or WSL. See README." -ForegroundColor Yellow; return }
    }

    if ($backend -eq 'native') {
        if (-not $bash)     { Write-Host "flux: Git Bash not found (needed for native mode)." -ForegroundColor Yellow; return }
        if (-not $hasPsmux) { Write-Host "flux: psmux not found. Install it:  scoop install psmux" -ForegroundColor Yellow; return }
        # bash binds positional args after the -c command string -> safe arg passing.
        & $bash -lc '"$HOME/.flux/bin/flux" "$@"' flux @args
    }
    else {
        $distro = $env:FLUX_WSL_DISTRO
        if (-not $distro) {
            $distro = (wsl.exe -l -q 2>$null | ForEach-Object { ($_ -replace "\x00", "").Trim() } | Where-Object { $_ } | Select-Object -First 1)
        }
        if (-not $distro) { Write-Host "flux: no WSL distro found. Install one, or set `$env:FLUX_WSL_DISTRO." -ForegroundColor Yellow; return }
        # resolve the absolute path once, then direct-exec (wsl forwards argv natively).
        $fluxpath = (& wsl.exe -d $distro -- bash -lc 'printf %s "$HOME/.flux/bin/flux"' 2>$null)
        if (-not $fluxpath) { Write-Host "flux: not installed in WSL '$distro'. Run ./install.sh inside the distro." -ForegroundColor Yellow; return }
        & wsl.exe -d $distro -- $fluxpath @args
    }
}
# === /flux ==================================================================
