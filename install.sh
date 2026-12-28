#!/usr/bin/env bash
# Install or uninstall afeef/skills into your coding agent(s).
# Works both from a local clone (./install.sh) and via curl | bash:
#   curl -fsSL https://raw.githubusercontent.com/afeef/skills/main/install.sh | bash
set -euo pipefail

REPO_URL="${AFEEF_SKILLS_REPO:-https://github.com/afeef/skills.git}"
DEFAULT_CLONE_DIR="${AFEEF_SKILLS_DIR:-$HOME/.local/share/afeef-skills}"

AGENTS="auto"
MODE="symlink"
ACTION="install"
DRY_RUN=0
CLONE_DIR="$DEFAULT_CLONE_DIR"

usage() {
  cat <<'EOF'
Usage: install.sh [OPTIONS]

Install or uninstall afeef/skills into one or more coding-agent harnesses.

Options:
  --agent <list>   Comma-separated harnesses to target, or 'auto' / 'all' (default: auto)
                   Supported: agents, claude, antigravity, codex, cursor, opencode
                   'auto' installs to ~/.agents/skills plus every detected harness.
  --copy           Copy skill directories instead of symlinking
  --uninstall      Remove installed skills from the targeted harness(es)
  --dry-run        Print actions without modifying the filesystem
  --dir <path>     Clone directory when running via curl | bash
                   (default: ~/.local/share/afeef-skills)
  -h, --help       Show this help message

Examples:
  ./install.sh                              # Auto-detect installed agents & symlink
  ./install.sh --agent claude,antigravity   # Target specific agents
  ./install.sh --agent all --copy           # Copy into every supported harness
  ./install.sh --dry-run                    # Preview changes
  ./install.sh --uninstall                  # Remove installed skills
EOF
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --agent)
      [ "$#" -ge 2 ] || { echo "Error: --agent requires a value" >&2; exit 1; }
      AGENTS="$2"; shift 2 ;;
    --copy)      MODE="copy"; shift ;;
    --uninstall) ACTION="uninstall"; shift ;;
    --dry-run)   DRY_RUN=1; shift ;;
    --dir)
      [ "$#" -ge 2 ] || { echo "Error: --dir requires a value" >&2; exit 1; }
      CLONE_DIR="$2"; shift 2 ;;
    -h|--help)   usage; exit 0 ;;
    *)           echo "Unknown option: $1" >&2; usage >&2; exit 1 ;;
  esac
done

run_cmd() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '[dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

# Resolve source directory: local repo if script is inside one, otherwise clone/pull.
SOURCE_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ -f "$SCRIPT_DIR/charter/SKILL.md" ] || find "$SCRIPT_DIR" -maxdepth 2 -name SKILL.md -print -quit 2>/dev/null | grep -q .; then
    SOURCE_DIR="$SCRIPT_DIR"
  fi
fi

if [ -z "$SOURCE_DIR" ]; then
  if [ "$ACTION" = "install" ]; then
    if [ -d "$CLONE_DIR/.git" ]; then
      echo "Updating existing checkout at $CLONE_DIR..."
      run_cmd git -C "$CLONE_DIR" pull --ff-only -q
    else
      echo "Cloning $REPO_URL into $CLONE_DIR..."
      run_cmd mkdir -p "$(dirname "$CLONE_DIR")"
      run_cmd git clone -q "$REPO_URL" "$CLONE_DIR"
    fi
  fi
  SOURCE_DIR="$CLONE_DIR"
fi

# Discover skills automatically (every top-level directory containing SKILL.md)
SKILLS=()
if [ -d "$SOURCE_DIR" ]; then
  while IFS= read -r skill_file; do
    SKILLS+=("$(basename "$(dirname "$skill_file")")")
  done < <(find "$SOURCE_DIR" -mindepth 2 -maxdepth 2 -name SKILL.md | sort)
fi

if [ "${#SKILLS[@]}" -eq 0 ]; then
  if [ "$DRY_RUN" -eq 1 ] && [ ! -d "$SOURCE_DIR" ]; then
    SKILLS=(charter blueprint integrate launch)
  else
    echo "Error: no skills (*/SKILL.md) found in $SOURCE_DIR" >&2
    exit 1
  fi
fi

# Map harness name -> skills directory
target_dir_for() {
  case "$1" in
    agents)      printf '%s\n' "$HOME/.agents/skills" ;;
    claude)      printf '%s\n' "$HOME/.claude/skills" ;;
    antigravity) printf '%s\n' "$HOME/.gemini/config/skills" ;;
    codex)       printf '%s\n' "$HOME/.codex/skills" ;;
    cursor)      printf '%s\n' "$HOME/.cursor/skills" ;;
    opencode)    printf '%s\n' "$HOME/.config/opencode/skills" ;;
    *)           echo "Unknown agent harness: $1" >&2; exit 1 ;;
  esac
}

# Resolve target harnesses
SELECTED=()
if [ "$AGENTS" = "all" ]; then
  SELECTED=(agents claude antigravity codex cursor opencode)
elif [ "$AGENTS" = "auto" ]; then
  SELECTED=(agents)
  [ -d "$HOME/.claude" ]         || command -v claude >/dev/null 2>&1 && SELECTED+=(claude)
  [ -d "$HOME/.gemini/config" ]  || command -v agy    >/dev/null 2>&1 && SELECTED+=(antigravity)
  [ -d "$HOME/.codex" ]          || command -v codex  >/dev/null 2>&1 && SELECTED+=(codex)
  [ -d "$HOME/.cursor" ]         || command -v cursor >/dev/null 2>&1 && SELECTED+=(cursor)
  [ -d "$HOME/.config/opencode" ] || command -v opencode >/dev/null 2>&1 && SELECTED+=(opencode)
else
  IFS=',' read -r -a SELECTED <<< "$AGENTS"
fi

echo "Skills (${#SKILLS[@]}): ${SKILLS[*]}"
echo "Targets (${#SELECTED[@]}): ${SELECTED[*]}"
echo "Action: $ACTION ($MODE)"
echo ""

for harness in "${SELECTED[@]}"; do
  dest_root="$(target_dir_for "$harness")"
  if [ "$ACTION" = "install" ]; then
    run_cmd mkdir -p "$dest_root"
    for skill in "${SKILLS[@]}"; do
      src="$SOURCE_DIR/$skill"
      dst="$dest_root/$skill"
      if [ "$MODE" = "symlink" ]; then
        if [ -d "$dst" ] && [ ! -L "$dst" ]; then
          run_cmd rm -rf "$dst"
        fi
        run_cmd ln -sfn "$src" "$dst"
      else
        run_cmd rm -rf "$dst"
        run_cmd cp -R "$src" "$dst"
      fi
    done
    echo "  [OK] $harness -> $dest_root"
  else
    for skill in "${SKILLS[@]}"; do
      dst="$dest_root/$skill"
      if [ -L "$dst" ] || [ -d "$dst" ]; then
        run_cmd rm -rf "$dst"
      fi
    done
    echo "  [REMOVED] $harness -> $dest_root"
  fi
done

echo ""
if [ "$ACTION" = "install" ]; then
  echo "Done! Restart your coding agent (or open a new session) to load the skills."
  echo "To update later: git -C \"$SOURCE_DIR\" pull"
else
  echo "Done! Removed afeef/skills from: ${SELECTED[*]}"
fi
