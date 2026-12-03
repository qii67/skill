#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROMOTED_BUCKETS=("productivity" "engineering" "design" "learning")
DEFAULT_TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
)

MODE="install"
FORCE=0
TARGETS=()

usage() {
  cat <<EOF
Usage: $(basename "$0") [options]

Symlinks promoted skills (productivity/, engineering/, design/ & learning/) flat into global agent skill directories.
Skills in skills/in-progress/ are intentionally skipped.

Options:
  --install         Create/update symlinks (default)
  --uninstall       Remove symlinks pointing into this repository
  --status          Show current symlink status
  --target <dir>    Override target skills directory (repeatable)
  --force           Replace conflicting symlinks pointing elsewhere
  -h, --help        Show this help
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --install) MODE="install"; shift ;;
    --uninstall) MODE="uninstall"; shift ;;
    --status) MODE="status"; shift ;;
    --target)
      TARGETS+=("$2")
      shift 2
      ;;
    --force) FORCE=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

if [[ ${#TARGETS[@]} -eq 0 ]]; then
  TARGETS=("${DEFAULT_TARGETS[@]}")
fi

collect_promoted_skills() {
  local bucket dir
  for bucket in "${PROMOTED_BUCKETS[@]}"; do
    [[ -d "$REPO_ROOT/skills/$bucket" ]] || continue
    for dir in "$REPO_ROOT/skills/$bucket"/*; do
      [[ -d "$dir" && -f "$dir/SKILL.md" ]] || continue
      printf '%s\n' "$dir"
    done
  done
}

prune_stale_repo_links() {
  local target_dir="$1"
  [[ -d "$target_dir" ]] || return 0
  local entry resolved
  for entry in "$target_dir"/*; do
    [[ -L "$entry" ]] || continue
    resolved="$(readlink "$entry" || true)"
    if [[ "$resolved" == "$REPO_ROOT/skills/"* && ! -e "$entry" ]]; then
      rm -f "$entry"
      echo "  [pruned]  $entry (stale symlink)"
    fi
  done
}

do_install() {
  local skills=()
  while IFS= read -r line; do
    skills+=("$line")
  done < <(collect_promoted_skills)

  for target_dir in "${TARGETS[@]}"; do
    mkdir -p "$target_dir"
    echo "==> Target: $target_dir"
    prune_stale_repo_links "$target_dir"

    for src in "${skills[@]}"; do
      local name dest existing
      name="$(basename "$src")"
      dest="$target_dir/$name"

      if [[ -L "$dest" ]]; then
        existing="$(readlink "$dest")"
        if [[ "$existing" == "$src" ]]; then
          echo "  [ok]      $name -> $src"
        elif [[ "$FORCE" -eq 1 ]]; then
          ln -sfn "$src" "$dest"
          echo "  [updated] $name -> $src (replaced $existing)"
        else
          echo "  [skip]    $name already links to $existing (use --force to replace)" >&2
        fi
      elif [[ -e "$dest" ]]; then
        echo "  [conflict] $dest exists and is not a symlink; skipping to avoid data loss" >&2
      else
        ln -s "$src" "$dest"
        echo "  [linked]  $name -> $src"
      fi
    done
  done
}

do_uninstall() {
  for target_dir in "${TARGETS[@]}"; do
    [[ -d "$target_dir" ]] || continue
    echo "==> Cleaning: $target_dir"
    local entry resolved
    for entry in "$target_dir"/*; do
      [[ -L "$entry" ]] || continue
      resolved="$(readlink "$entry" || true)"
      if [[ "$resolved" == "$REPO_ROOT/skills/"* ]]; then
        rm -f "$entry"
        echo "  [removed] $(basename "$entry")"
      fi
    done
  done
}

do_status() {
  local skills=()
  while IFS= read -r line; do
    skills+=("$line")
  done < <(collect_promoted_skills)

  for target_dir in "${TARGETS[@]}"; do
    echo "==> Status: $target_dir"
    for src in "${skills[@]}"; do
      local name dest existing
      name="$(basename "$src")"
      dest="$target_dir/$name"
      if [[ -L "$dest" ]]; then
        existing="$(readlink "$dest")"
        if [[ "$existing" == "$src" ]]; then
          echo "  [installed] $name"
        else
          echo "  [other]     $name -> $existing"
        fi
      elif [[ -e "$dest" ]]; then
        echo "  [directory] $name (non-symlink)"
      else
        echo "  [missing]   $name"
      fi
    done
  done
}

case "$MODE" in
  install) do_install ;;
  uninstall) do_uninstall ;;
  status) do_status ;;
esac
