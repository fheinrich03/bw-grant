# bw-grant

Time-limited access to Bitwarden for AI agents (Claude Code and others), for one or more vaults.

- `bw-grant` is for you: it unlocks a vault with your master password and shares the session key
  with agents for a few minutes (default 2, max 60). Then it locks the vault again.
- `bwa` is for agents: the Bitwarden CLI (`bw`) with that session key. Without an active grant it fails.

The agent never sees your master password and never holds a vault that stays unlocked.

## Install

Needs macOS, the [Bitwarden CLI](https://bitwarden.com/help/cli/), `jq` and (for the picker) `fzf`.

```sh
brew install bitwarden-cli jq fzf
git clone https://github.com/fheinrich03/bw-grant.git ~/repos/bw-grant
~/repos/bw-grant/install.sh
```

`install.sh` links both scripts into `~/.local/bin`, creates `~/.config/bw-grant/vaults` and adds Claude Code
permission rules to `~/.claude/settings.json`: ask before every `bw`, `bwa` and `bw-grant` call (also in auto mode),
and deny reading `~/.bw-session*`.

## Vaults

`~/.config/bw-grant/vaults` lists your Bitwarden accounts, one per line:

```
# <alias> <email> [server]   server defaults to bitwarden.com
me     you@example.com     https://vault.bitwarden.eu
team   team@example.com
```

Each vault gets its own Bitwarden CLI data dir (`~/.local/share/bw-grant/<alias>`), so all of them can stay logged in.
Log in once per vault:

```sh
bw-grant login me
```

If the login fails with "No providers available for this client", your two-step login method (passkey/FIDO2, Duo)
does not work in the Bitwarden CLI. Log in with your personal API key instead
(web vault → Settings → Security → Keys → View API key). Unlocking still needs your master password.

```sh
bw-grant login me --apikey
```

## Use

```sh
bw-grant              # pick a vault (fzf), type its master password, 2 min access
bw-grant me 10        # vault "me" for 10 min
bw-grant status       # active grants and until when
bw-grant lock         # lock all vaults now (or: bw-grant lock me)
bw-grant vaults       # configured vaults
```

The password prompt names the vault and its email, so you know which master password to type.

Agents:

```sh
bwa list items --search "Synology" | jq -r '.[].name'   # uses the one vault with an active grant
bwa --vault team get item "<name>"                      # required when several grants are active
```

## Agent skill

Tell your agent how to use it, for example in a skill or `CLAUDE.md`:

- Never unlock the vault yourself and never ask for the master password. Ask the human to run `bw-grant [vault] [minutes]`.
- Use only `bwa`. If it says no grant is active, ask for one; do not work around it.
- Never read `~/.bw-session*`, never print the session key, never write secret values into files, commits or chat.
