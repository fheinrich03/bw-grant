#!/usr/bin/env bash
# Installs bwg and bwa into ~/.local/bin (as symlinks, so `git pull` updates them),
# creates ~/.config/bw-grant/vaults from vaults.example if it is missing,
# and adds the Claude Code permission rules to ~/.claude/settings.json:
#   ask:  every bw / bwa / bwg call needs your approval, also in auto mode
#   deny: Claude may not read the session key files ~/.bw-session.* with its Read tool
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin"
settings="$HOME/.claude/settings.json"
config="$HOME/.config/bw-grant/vaults"

command -v bw >/dev/null || { echo "Install the Bitwarden CLI first: brew install bitwarden-cli" >&2; exit 1; }
command -v jq >/dev/null || { echo "Install jq first: brew install jq" >&2; exit 1; }
command -v fzf >/dev/null || echo "Tip: install fzf for the vault picker (brew install fzf). Without it bwg shows a numbered list."

mkdir -p "$bin"
for f in bwg bwa; do
  chmod 755 "$src/$f"
  ln -sf "$src/$f" "$bin/$f"
  echo "linked $bin/$f"
done
# The command used to be called bw-grant: remove that old link
if [ -L "$bin/bw-grant" ]; then
  rm "$bin/bw-grant"
  echo "removed old link $bin/bw-grant (the command is now bwg)"
fi
case ":$PATH:" in
  *":$bin:"*) ;;
  *) echo "Note: $bin is not in your PATH. Add it (fish: fish_add_path $bin)." ;;
esac

if [ ! -f "$config" ]; then
  mkdir -p "$(dirname "$config")"
  cp "$src/vaults.example" "$config"
  echo "created $config: put your vaults in, then run 'bwg login <vault>' once per vault"
fi

mkdir -p "$(dirname "$settings")"
[ -f "$settings" ] || echo '{}' >"$settings"
cp "$settings" "$settings.bak-bw-grant"
tmp=$(mktemp)
jq '.permissions.ask = ((.permissions.ask // []) - ["Bash(bw-grant *)"] + ["Bash(bw *)", "Bash(bwa *)", "Bash(bwg *)"] | unique)
  | .permissions.deny = ((.permissions.deny // []) + ["Read(~/.bw-session*)"] | unique)' "$settings" >"$tmp"
cat "$tmp" >"$settings"
rm -f "$tmp"
echo "Claude Code rules added to $settings (backup: $settings.bak-bw-grant)"
