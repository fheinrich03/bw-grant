#!/usr/bin/env bash
# Installs bw-grant and bwa into ~/.local/bin (as symlinks, so `git pull` updates them),
# creates ~/.config/bw-grant/vaults from vaults.example if it is missing,
# and adds the Claude Code permission rules to ~/.claude/settings.json:
#   ask:  every bw / bwa / bw-grant call needs your approval, also in auto mode
#   deny: Claude may not read the session key files ~/.bw-session.* with its Read tool
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
bin="$HOME/.local/bin"
settings="$HOME/.claude/settings.json"
config="$HOME/.config/bw-grant/vaults"

command -v bw >/dev/null || { echo "Install the Bitwarden CLI first: brew install bitwarden-cli" >&2; exit 1; }
command -v jq >/dev/null || { echo "Install jq first: brew install jq" >&2; exit 1; }
command -v fzf >/dev/null || echo "Tip: install fzf for the vault picker (brew install fzf). Without it bw-grant shows a numbered list."

mkdir -p "$bin"
for f in bw-grant bwa; do
  chmod 755 "$src/$f"
  ln -sf "$src/$f" "$bin/$f"
  echo "linked $bin/$f"
done
case ":$PATH:" in
  *":$bin:"*) ;;
  *) echo "Note: $bin is not in your PATH. Add it (fish: fish_add_path $bin)." ;;
esac

if [ ! -f "$config" ]; then
  mkdir -p "$(dirname "$config")"
  cp "$src/vaults.example" "$config"
  echo "created $config: put your vaults in, then run 'bw-grant login <vault>' once per vault"
fi

mkdir -p "$(dirname "$settings")"
[ -f "$settings" ] || echo '{}' >"$settings"
cp "$settings" "$settings.bak-bw-grant"
tmp=$(mktemp)
jq '.permissions.ask = ((.permissions.ask // []) + ["Bash(bw *)", "Bash(bwa *)", "Bash(bw-grant *)"] | unique)
  | .permissions.deny = ((.permissions.deny // []) + ["Read(~/.bw-session*)"] | unique)' "$settings" >"$tmp"
cat "$tmp" >"$settings"
rm -f "$tmp"
echo "Claude Code rules added to $settings (backup: $settings.bak-bw-grant)"
