#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${HOME}/.gemini/config/skills"
DRY_RUN=0
INSTALL_BASE=0

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=1
      shift
      ;;
    --install-base)
      INSTALL_BASE=1
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
BEEKEEPER_SKILLS=("deliver" "project-bootstrap")
REQUIRED_BASE_SKILLS=(
  "grilling"
  "grill-with-docs"
  "domain-modeling"
  "to-spec"
  "to-tickets"
  "implement"
  "tdd"
  "code-review"
  "setup-matt-pocock-skills"
)

if [[ "${DRY_RUN}" -eq 0 ]]; then
  mkdir -p "${TARGET_DIR}"
fi

for skill in "${BEEKEEPER_SKILLS[@]}"; do
  src="${REPO_ROOT}/skills/${skill}"
  dst="${TARGET_DIR}/${skill}"
  if [[ ! -f "${src}/SKILL.md" ]]; then
    echo "Missing source skill: ${src}" >&2
    exit 1
  fi
  if [[ "${DRY_RUN}" -eq 1 ]]; then
    echo "[dry-run] Would install '${skill}' -> ${dst}"
  else
    mkdir -p "${dst}"
    cp -R "${src}/." "${dst}/"
    echo "[installed] ${skill} -> ${dst}"
  fi
done

MISSING_BASE=()
for base in "${REQUIRED_BASE_SKILLS[@]}"; do
  if [[ ! -f "${TARGET_DIR}/${base}/SKILL.md" ]]; then
    MISSING_BASE+=("${base}")
  fi
done

if [[ "${#MISSING_BASE[@]}" -eq 0 ]]; then
  echo "[ok] All 9 Matt Pocock base skills found in ${TARGET_DIR}"
else
  echo "[warn] Missing Matt Pocock base skills (${#MISSING_BASE[@]}): ${MISSING_BASE[*]}"
  if [[ "${INSTALL_BASE}" -eq 1 && "${DRY_RUN}" -eq 0 ]]; then
    echo "[info] Attempting upstream install via npx skills add mattpocock/skills ..."
    npx --yes skills add mattpocock/skills
  else
    echo "[hint] Install the Matt Pocock base skills from their official upstream source (e.g. 'npx skills add mattpocock/skills'), or run /project-bootstrap inside Antigravity."
  fi
fi
