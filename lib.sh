# Shared helpers for bw-grant and bwa. Sourced, not run.
# Every vault (Bitwarden account) gets its own Bitwarden CLI data dir, so several accounts can stay logged in.

BW_GRANT_CONFIG="${BW_GRANT_CONFIG:-$HOME/.config/bw-grant/vaults}"
BW_GRANT_DATA="$HOME/.local/share/bw-grant"

die() { echo "$*" >&2; exit 1; }

ensure_config() {
  [ -s "$BW_GRANT_CONFIG" ] || die "No vaults configured. Create $BW_GRANT_CONFIG: one line per vault, '<alias> <email> [server]'."
}

# Config lines without comments and blank lines: <alias> <email> [server]
vault_lines() { grep -v -E '^[[:space:]]*(#|$)' "$BW_GRANT_CONFIG"; }
vault_aliases() { vault_lines | awk '{print $1}'; }

# vault_field <alias> <column>: 2 = email, 3 = server (empty if not set)
vault_field() { vault_lines | awk -v a="$1" -v i="$2" '$1 == a {print $i}'; }

require_vault() {
  vault_aliases | grep -qxF -- "$1" || die "Unknown vault '$1'. Configured: $(vault_aliases | paste -sd' ' -)"
}

key_file() { echo "$HOME/.bw-session.$1"; }
timer_file() { echo "$HOME/.bw-session.$1.timer"; }
vault_dir() { echo "$BW_GRANT_DATA/$1"; }

# bw_in <alias> <bw args...>: run bw against that vault's data dir
bw_in() {
  local vault=$1
  shift
  BITWARDENCLI_APPDATA_DIR="$(vault_dir "$vault")" bw "$@"
}
