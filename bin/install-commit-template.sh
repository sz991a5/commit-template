#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: install-commit-template.sh [options]

Install .gitmessage and point git at it.

Options:
  --target DIR   Install into DIR instead of $HOME
  --dry-run      Print actions without writing
  --no-config    Copy the template but do not change git config
  --uninstall    Remove the installed template and unset commit.template
  -h, --help     Show this help
USAGE
}

TARGET="${HOME:-}"
DRY_RUN=0
NO_CONFIG=0
UNINSTALL=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --target)
      [ "$#" -ge 2 ] || { echo 'missing value for --target' >&2; exit 2; }
      TARGET="$2"
      shift 2
      ;;
    --target=*)
      TARGET="${1#*=}"
      shift
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --no-config)
      NO_CONFIG=1
      shift
      ;;
    --uninstall)
      UNINSTALL=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "unknown option: $1" >&2
      exit 2
      ;;
  esac
done

[ -n "$TARGET" ] || { echo 'target directory is required' >&2; exit 2; }

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
SOURCE="$REPO_ROOT/.gitmessage"
DEST="$TARGET/.gitmessage"

run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf 'dry-run: %s\n' "$*"
  else
    "$@"
  fi
}

if [ "$UNINSTALL" -eq 1 ]; then
  if [ -f "$DEST" ]; then
    run rm -f "$DEST"
  fi
  if [ "$NO_CONFIG" -eq 0 ] && command -v git >/dev/null 2>&1; then
    if git config --global --get commit.template >/dev/null 2>&1; then
      run git config --global --unset commit.template
    fi
  fi
  exit 0
fi

[ -f "$SOURCE" ] || { echo "template not found: $SOURCE" >&2; exit 1; }
[ -d "$TARGET" ] || run mkdir -p "$TARGET"

if [ -f "$DEST" ] && ! cmp -s "$SOURCE" "$DEST"; then
  backup="$DEST.bak.$(date +%Y%m%d%H%M%S)"
  run cp -p "$DEST" "$backup"
  printf 'backup: %s\n' "$backup"
fi

run cp "$SOURCE" "$DEST"

if [ "$NO_CONFIG" -eq 0 ]; then
  if command -v git >/dev/null 2>&1; then
    run git config --global commit.template "$DEST"
  else
    printf 'git not found; set commit.template to %s manually\n' "$DEST" >&2
  fi
fi

printf 'installed: %s\n' "$DEST"
