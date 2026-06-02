#!/usr/bin/env bash
# Package each source skill directory in skills/ into a .skill archive in dist/.
#
# A .skill file is a zip archive containing the skill's directory at top level
# (e.g. dist/lgtm-stack.skill contains lgtm-stack/SKILL.md, lgtm-stack/...).
# This matches the layout produced by Anthropic's package_skill.py and the
# layout consumed by Claude environments that load .skill files.
#
# Usage:
#   ./scripts/package.sh              # Package all skills
#   ./scripts/package.sh lgtm-stack   # Package one skill
#
# Run from the repo root.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_DIR="${REPO_ROOT}/skills"
DIST_DIR="${REPO_ROOT}/dist"

# Choose which skills to package: all (if no args) or just the named ones.
if [[ $# -eq 0 ]]; then
  mapfile -t targets < <(find "${SKILLS_DIR}" -maxdepth 1 -mindepth 1 -type d -printf '%f\n' | sort)
else
  targets=("$@")
fi

mkdir -p "${DIST_DIR}"

for skill in "${targets[@]}"; do
  source_dir="${SKILLS_DIR}/${skill}"
  output="${DIST_DIR}/${skill}.skill"

  if [[ ! -d "${source_dir}" ]]; then
    echo "ERROR: skills/${skill}/ does not exist" >&2
    exit 1
  fi

  if [[ ! -f "${source_dir}/SKILL.md" ]]; then
    echo "ERROR: skills/${skill}/SKILL.md does not exist — every skill needs a SKILL.md" >&2
    exit 1
  fi

  # Remove old artifact so we don't accidentally accumulate stale entries
  rm -f "${output}"

  # Zip with the skill name as the top-level directory
  # The -X flag strips extra attributes for reproducible builds across systems
  (cd "${SKILLS_DIR}" && zip -rX "${output}" "${skill}" -x "*.DS_Store" "*__pycache__*" "*.pyc" > /dev/null)

  size_kb=$(du -k "${output}" | cut -f1)
  echo "  built dist/${skill}.skill (${size_kb} KB)"
done

echo ""
echo "Done. Built ${#targets[@]} skill(s) into dist/."
