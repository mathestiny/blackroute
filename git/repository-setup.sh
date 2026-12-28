#!/usr/bin/env bash
set -euo pipefail

# Run locally on GIT01 after reviewing account names and paths.
# This script creates a bare repository only; it does not configure SSH keys.
GIT_USER="${GIT_USER:-git}"
REPO_PATH="${REPO_PATH:-/srv/git/network-configs.git}"

if [[ "${EUID}" -ne 0 ]]; then
  echo "Run as root, for example: sudo GIT_USER=git REPO_PATH=/srv/git/network-configs.git $0" >&2
  exit 1
fi

if ! id "$GIT_USER" >/dev/null 2>&1; then
  echo "Git service account '$GIT_USER' does not exist. Create and review it first." >&2
  exit 1
fi

if [[ -e "$REPO_PATH" ]]; then
  echo "Refusing to overwrite existing path: $REPO_PATH" >&2
  exit 1
fi

install -d -o "$GIT_USER" -g "$GIT_USER" -m 0750 "$(dirname "$REPO_PATH")"
sudo -u "$GIT_USER" git init --bare "$REPO_PATH"
echo "Created bare repository at $REPO_PATH"
