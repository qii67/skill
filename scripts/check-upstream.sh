#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILTER_SKILL="${1:-}"

WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/skill-upstream.XXXXXX")"
trap 'rm -rf "$WORK_DIR"' EXIT

echo "Fetching latest upstream snapshots into $WORK_DIR ..."
git clone --quiet --depth 1 https://github.com/mattpocock/skills.git "$WORK_DIR/mattpocock"
git clone --quiet --depth 1 --filter=blob:none --sparse https://github.com/cursor/plugins.git "$WORK_DIR/cursor-plugins"
git -C "$WORK_DIR/cursor-plugins" sparse-checkout set \
  pstack/skills/interrogate \
  pstack/skills/unslop \
  cursor-team-kit/skills/deslop >/dev/null 2>&1
git clone --quiet --depth 1 --filter=blob:none --sparse https://github.com/cathrynlavery/diagram-design.git "$WORK_DIR/diagram-design"
git -C "$WORK_DIR/diagram-design" sparse-checkout set \
  skills/diagram-design >/dev/null 2>&1
git clone --quiet --depth 1 --filter=blob:none --sparse https://github.com/janestreet/agent_skills.git "$WORK_DIR/janestreet"
git -C "$WORK_DIR/janestreet" sparse-checkout set \
  socratic-tutor >/dev/null 2>&1
git clone --quiet --depth 1 --filter=blob:none --sparse https://github.com/guicortei/feynman-technique.git "$WORK_DIR/feynman-technique"
git -C "$WORK_DIR/feynman-technique" sparse-checkout set \
  skills/feynman-technique >/dev/null 2>&1

# Format: local_rel_path|upstream_abs_path|upstream_label
MAPPINGS=(
  "skills/productivity/grill|$WORK_DIR/mattpocock/skills/productivity/grill-me|mattpocock/skills:grill-me"
  "skills/productivity/grilling|$WORK_DIR/mattpocock/skills/productivity/grilling|mattpocock/skills:grilling"
  "skills/productivity/unslop|$WORK_DIR/cursor-plugins/pstack/skills/unslop|cursor/plugins:pstack/unslop"
  "skills/productivity/handoff|$WORK_DIR/mattpocock/skills/productivity/handoff|mattpocock/skills:handoff"
  "skills/engineering/to-spec|$WORK_DIR/mattpocock/skills/engineering/to-spec|mattpocock/skills:to-spec"
  "skills/engineering/implement|$WORK_DIR/mattpocock/skills/engineering/implement|mattpocock/skills:implement"
  "skills/engineering/tdd|$WORK_DIR/mattpocock/skills/engineering/tdd|mattpocock/skills:tdd"
  "skills/engineering/code-review|$WORK_DIR/mattpocock/skills/engineering/code-review|mattpocock/skills:code-review"
  "skills/engineering/interrogate|$WORK_DIR/cursor-plugins/pstack/skills/interrogate|cursor/plugins:pstack/interrogate"
  "skills/engineering/deslop|$WORK_DIR/cursor-plugins/cursor-team-kit/skills/deslop|cursor/plugins:cursor-team-kit/deslop"
  "skills/design/diagram-design|$WORK_DIR/diagram-design/skills/diagram-design|cathrynlavery/diagram-design:diagram-design"
  "skills/learning/socratic-tutor|$WORK_DIR/janestreet/socratic-tutor|janestreet/agent_skills:socratic-tutor"
  "skills/learning/feynman-technique|$WORK_DIR/feynman-technique/skills/feynman-technique|guicortei/feynman-technique:feynman-technique"
)

echo ""
for entry in "${MAPPINGS[@]}"; do
  IFS='|' read -r local_rel upstream_dir label <<< "$entry"
  skill_name="$(basename "$local_rel")"
  if [[ -n "$FILTER_SKILL" && "$FILTER_SKILL" != "$skill_name" ]]; then
    continue
  fi

  local_file="$REPO_ROOT/$local_rel/SKILL.md"
  upstream_file="$upstream_dir/SKILL.md"

  if diff -u "$upstream_file" "$local_file" >/dev/null 2>&1; then
    printf "  [identical] %-18s (%s)\n" "$skill_name" "$label"
  else
    printf "  [diverged]  %-18s (%s)\n" "$skill_name" "$label"
    if [[ -n "$FILTER_SKILL" ]]; then
      echo "----------------------------------------"
      diff -u "$upstream_file" "$local_file" || true
      echo "----------------------------------------"
    fi
  fi
done

if [[ -z "$FILTER_SKILL" ]]; then
  echo ""
  echo "Tip: Run './scripts/check-upstream.sh <skill-name>' to inspect the full unified diff against upstream."
fi
