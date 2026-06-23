#!/usr/bin/env bash
# flux installer for Linux, macOS, and WSL.
# Run from the cloned repo:   ./install.sh
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
DEST="${FLUX_HOME:-$HOME/.flux}"
BINDIR="${FLUX_BIN:-$HOME/.local/bin}"

echo "flux installer"
echo "  source : $SRC"
echo "  install: $DEST"

# ---- preflight -------------------------------------------------------------
warn=0
if ! command -v tmux >/dev/null 2>&1; then
  echo "  ! 'tmux' not found. Install it, then re-run:"
  echo "      Debian/Ubuntu : sudo apt install tmux"
  echo "      Fedora        : sudo dnf install tmux"
  echo "      Arch          : sudo pacman -S tmux"
  echo "      macOS (brew)  : brew install tmux"
  warn=1
fi
# Look for claude the same way flux does at runtime (PATH, then nvm / common dirs),
# so an nvm-installed claude is not falsely reported missing.
claude_found=0
command -v claude >/dev/null 2>&1 && claude_found=1
if [ "$claude_found" = 0 ]; then
  for d in "$HOME"/.nvm/versions/node/*/bin "$HOME/.local/bin" /usr/local/bin /opt/homebrew/bin; do
    [ -x "$d/claude" ] && { claude_found=1; break; }
  done
fi
if [ "$claude_found" = 0 ]; then
  echo "  ! 'claude' (Claude Code) not found on PATH or in nvm/.local/usr/local."
  echo "      Install: https://docs.anthropic.com/en/docs/claude-code/overview"
  warn=1
fi

# ---- install files ---------------------------------------------------------
mkdir -p "$DEST/bin" "$DEST/personas" "$DEST/run"
cp "$SRC/bin/flux" "$DEST/bin/flux"
cp -R "$SRC/personas/." "$DEST/personas/"

# normalize line endings (in case the checkout introduced CRLF) - portable sed -i
find "$DEST/bin" "$DEST/personas" -type f -print0 2>/dev/null | while IFS= read -r -d '' f; do
  sed -i.bak 's/\r$//' "$f" 2>/dev/null && rm -f "$f.bak" 2>/dev/null || true
done
chmod 755 "$DEST/bin/flux"
chmod 700 "$DEST/run" 2>/dev/null || true

# ---- put 'flux' on PATH ----------------------------------------------------
mkdir -p "$BINDIR"
ln -sf "$DEST/bin/flux" "$BINDIR/flux" 2>/dev/null || cp "$DEST/bin/flux" "$BINDIR/flux"
case ":$PATH:" in
  *":$BINDIR:"*) ;;
  *) echo "  > add $BINDIR to PATH:  echo 'export PATH=\"$BINDIR:\$PATH\"' >> ~/.bashrc && source ~/.bashrc" ;;
esac

# Note: flux launches its agents with --dangerously-skip-permissions and accepts
# Claude's first-run prompts itself at runtime. The installer does NOT modify your
# Claude config. To run the agents with prompts instead, set FLUX_PERMS (see README).

# ---- your chat handle (what the agents call you) ---------------------------
existing="$(grep -E '^me_name=' "$DEST/config" 2>/dev/null | cut -d= -f2- || true)"
name="${FLUX_SETUP_NAME:-}"
if [ -z "$name" ] && [ -z "$existing" ] && [ -t 0 ]; then
  printf 'What should the agents call you? [%s]: ' "${USER:-you}"
  IFS= read -r name || true
fi
name="$(printf '%s' "${name:-}" | tr -d '[:space:]@')"
if [ -n "$name" ]; then
  touch "$DEST/config"; grep -v -E '^me_name=' "$DEST/config" > "$DEST/config.tmp" 2>/dev/null || true
  echo "me_name=$name" >> "$DEST/config.tmp"; mv "$DEST/config.tmp" "$DEST/config"
  echo "  > handle set to @$name  (change anytime: flux me <name>, or /me in chat)"
elif [ -z "$existing" ]; then
  echo "  > no handle set yet - flux will ask in your first chat (or run: flux me <name>)"
fi

echo ""
if [ "$warn" = 1 ]; then echo "Installed with warnings above (resolve them before launching)."; else echo "Installed."; fi
echo "Try:   flux --chat"
echo "       flux --persona droids --chat        (F8 toggles chat <-> transcripts)"
echo "       flux --persona list"
