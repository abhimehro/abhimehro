#!/usr/bin/env bash
# Create script for SSH-mode per-workspace environment.
# In SSH mode, Orca handles repo import via its own git/filesystem providers.
# This script verifies SSH connectivity and emits the connection block Orca dials.
#
# Required configuration (env var, or key in state file):
#   ORCA_SSH_HOST / ssh_host       — SSH hostname or config alias
#   ORCA_SSH_USER / ssh_username   — SSH username
#   ORCA_PROJECT_ROOT / project_root — absolute path to repo on the host
#
# Optional:
#   ORCA_SSH_PORT / ssh_port       — SSH port (default: SSH config or 22)
#   ORCA_SSH_IDENTITY / ssh_identity_file — path to SSH private key
#   ORCA_STATE_FILE                — path to state JSON (default: ./scripts/orca-vm/local-ssh-state.json)
#
# Requires: node, ssh
set -euo pipefail

# Check dependencies before doing anything else
command -v node >/dev/null 2>&1 || { echo "create: node is required but not found on PATH" >&2; exit 1; }
command -v ssh >/dev/null 2>&1 || { echo "create: ssh is required but not found on PATH" >&2; exit 1; }

STATE_FILE="${ORCA_STATE_FILE:-./scripts/orca-vm/local-ssh-state.json}"

state_value() {
  local key="$1"
  [ -f "$STATE_FILE" ] || return 0
  node -e '
    const fs = require("fs");
    try {
      const d = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
      const v = d[process.argv[2]];
      if (v !== undefined && v !== null) process.stdout.write(String(v));
    } catch (e) {
      console.error("create: failed to parse state file " + process.argv[1] + ": " + e.message);
      process.exit(1);
    }
  ' "$STATE_FILE" "$key"
}

env_value() {
  local name="$1" state_key="$2" fallback="$3"
  local val="${!name:-}"
  if [ -z "$val" ] && [ -f "$STATE_FILE" ]; then
    if ! val="$(state_value "$state_key")"; then
      echo "create: error reading $state_key from state file" >&2
      return 1
    fi
  fi
  if [ -z "$val" ]; then val="$fallback"; fi
  printf '%s' "$val"
}

SSH_HOST="$(env_value ORCA_SSH_HOST ssh_host "")" || exit 1
SSH_USER="$(env_value ORCA_SSH_USER ssh_username "")" || exit 1
PROJECT_ROOT="$(env_value ORCA_PROJECT_ROOT project_root "")" || exit 1
SSH_IDENTITY="$(env_value ORCA_SSH_IDENTITY ssh_identity_file "")" || exit 1

SSH_PORT_EXPLICIT=""
SSH_PORT="$(env_value ORCA_SSH_PORT ssh_port "")" || exit 1
[ -n "$SSH_PORT" ] && SSH_PORT_EXPLICIT=1

: "${SSH_IDENTITY:=}"

[ -n "$SSH_HOST" ] || { echo "create: SSH_HOST is required (set ORCA_SSH_HOST or ssh_host in state file)" >&2; exit 1; }
[ -n "$SSH_USER" ] || { echo "create: SSH_USER is required (set ORCA_SSH_USER or ssh_username in state file)" >&2; exit 1; }
[ -n "$PROJECT_ROOT" ] || { echo "create: PROJECT_ROOT is required (set ORCA_PROJECT_ROOT or project_root in state file)" >&2; exit 1; }

if [ -n "$SSH_PORT" ]; then
  if ! [[ "$SSH_PORT" =~ ^[0-9]+$ ]] || [ "$SSH_PORT" -lt 1 ] || [ "$SSH_PORT" -gt 65535 ]; then
    echo "create: invalid SSH port '$SSH_PORT' (must be 1-65535)" >&2
    exit 1
  fi
fi

# Build options for ssh -G resolution. These same options are used for the probe
# so that Match user/host blocks resolve identically.
ssh_opts=(-o BatchMode=yes -o ConnectTimeout=10)
[ -n "$SSH_PORT_EXPLICIT" ] && ssh_opts+=(-p "$SSH_PORT")
[ -n "$SSH_IDENTITY" ] && ssh_opts+=(-i "$SSH_IDENTITY" -o IdentitiesOnly=yes)

# Resolve SSH config with the SAME user and options as the probe.
# Extract ALL connection-relevant settings so the emitted JSON is self-contained
# and Orca does not need to resolve the alias itself.
echo "create: resolving SSH config for $SSH_USER@$SSH_HOST..." >&2
SSH_G="$(ssh -G "${ssh_opts[@]}" -l "$SSH_USER" "$SSH_HOST" 2>/dev/null)" || {
  echo "create: failed to resolve SSH config for $SSH_HOST" >&2
  exit 1
}

EFFECTIVE_HOSTNAME="$(echo "$SSH_G" | awk '/^hostname / {print $2; exit}')"
EFFECTIVE_PORT="$(echo "$SSH_G" | awk '/^port / {print $2; exit}')"
EFFECTIVE_USER="$(echo "$SSH_G" | awk '/^user / {print $2; exit}')"

# Extract proxyjump if configured
EFFECTIVE_PROXYJUMP="$(echo "$SSH_G" | awk '/^proxyjump / {print $2; exit}')"

# Use resolved values, falling back to explicit config
FINAL_HOST="${EFFECTIVE_HOSTNAME:-$SSH_HOST}"
FINAL_PORT="${SSH_PORT:-${EFFECTIVE_PORT:-22}}"
FINAL_USER="${SSH_USER:-${EFFECTIVE_USER}}"
# Only use explicit identity for the emitted JSON — agent-backed keys are
# resolved by Orca through its own SSH config. But include proxyjump if the
# alias requires it, since Orca cannot resolve alias-scoped ProxyJump.
FINAL_IDENTITY="$SSH_IDENTITY"
FINAL_PROXYJUMP="$EFFECTIVE_PROXYJUMP"

if ! [[ "$FINAL_PORT" =~ ^[0-9]+$ ]] || [ "$FINAL_PORT" -lt 1 ] || [ "$FINAL_PORT" -gt 65535 ]; then
  echo "create: invalid resolved SSH port '$FINAL_PORT'" >&2
  exit 1
fi

# Probe the ORIGINAL alias (not the resolved hostname) so alias-scoped settings
# like ProxyJump and IdentityFile are applied. The emitted JSON carries the
# resolved hostname plus any alias-scoped settings Orca needs.
# Probe stdout goes to stderr — stdout is reserved for the JSON result.
# Use || to capture exit code without set -e killing the script.
echo "create: verifying SSH to $SSH_USER@$SSH_HOST..." >&2
ssh_exit=0
ssh "${ssh_opts[@]}" -o RemoteCommand=none -l "$SSH_USER" "$SSH_HOST" 'command -v git >/dev/null 2>&1' >&2 || ssh_exit=$?

case $ssh_exit in
  0)
    ;;
  1)
    echo "create: git not found on remote host $SSH_HOST" >&2
    exit 1
    ;;
  *)
    echo "create: SSH connection to $SSH_HOST failed (exit $ssh_exit)" >&2
    exit 1
    ;;
esac

# Emit the SSH connection block. stdout is reserved for this JSON only.
echo "create: emitting connection block..." >&2
node -e '
  const [host, port, user, idf, proxyjump, root] = process.argv.slice(1);
  const target = {
    label: "local-mac",
    host,
    port: Number(port),
    username: user,
  };
  if (idf) { target.identityFile = idf; target.identitiesOnly = true; }
  if (proxyjump) { target.jumpHost = proxyjump; }
  const result = {
    schemaVersion: 1,
    connection: {
      type: "ssh",
      projectRoot: root,
      target,
    },
  };
  process.stdout.write(JSON.stringify(result));
' "$FINAL_HOST" "$FINAL_PORT" "$FINAL_USER" "$FINAL_IDENTITY" "$FINAL_PROXYJUMP" "$PROJECT_ROOT"
