#!/usr/bin/env bash
set -eu -o pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
XOOS_REPO="https://github.com/Roche-DIA-RDS-CSI/XOOS.git"
XOOS_TMP="/tmp/xoos-dotfiles"

# Skills to skip — these are XOOS-specific and not useful in other projects.
# Edit this list to control what gets copied.
SKIP_SKILLS=(
    benchmark-slurm
    benchmark-standalone
    ci-workflows
    cmake-build
    cpp-development
    nextflow-pipeline
)

# --- Find the project workspace ---
WORKSPACE_DIR=""
for dir in /workspaces/*/; do
    if [[ "$(realpath "$dir")" == "$(realpath "$DOTFILES_DIR")" ]]; then
        continue
    fi
    if [[ -d "$dir/.git" ]]; then
        WORKSPACE_DIR="$dir"
        break
    fi
done

if [[ -z "$WORKSPACE_DIR" ]]; then
    echo "dotfiles: no project workspace found under /workspaces/, skipping"
    exit 0
fi

echo "dotfiles: installing into $WORKSPACE_DIR"

# --- Sparse-clone XOOS .ona/ directory ---
rm -rf "$XOOS_TMP"
echo "dotfiles: cloning .ona/ from XOOS..."
if ! git clone --depth 1 --sparse --filter=blob:none "$XOOS_REPO" "$XOOS_TMP" 2>/dev/null; then
    echo "dotfiles: failed to clone XOOS repo, skipping"
    exit 0
fi

cd "$XOOS_TMP"
git sparse-checkout set .ona 2>/dev/null

if [[ ! -d "$XOOS_TMP/.ona" ]]; then
    echo "dotfiles: .ona/ not found in XOOS, skipping"
    rm -rf "$XOOS_TMP"
    exit 0
fi

# --- Copy MCP configs ---
mkdir -p "$WORKSPACE_DIR/.ona"

if [[ ! -f "$WORKSPACE_DIR/.ona/mcp-config.json" ]]; then
    cp "$XOOS_TMP/.ona/mcp-config.json" "$WORKSPACE_DIR/.ona/mcp-config.json"
    echo "dotfiles: copied mcp-config.json"
else
    echo "dotfiles: mcp-config.json already exists, skipping"
fi

# SSH MCP config (XOOS calls it ssh-mcp-config.template.json)
if [[ ! -f "$WORKSPACE_DIR/.ona/ssh-mcp-config.json" ]]; then
    if [[ -f "$XOOS_TMP/.ona/ssh-mcp-config.template.json" ]]; then
        cp "$XOOS_TMP/.ona/ssh-mcp-config.template.json" "$WORKSPACE_DIR/.ona/ssh-mcp-config.json"
        echo "dotfiles: copied ssh-mcp-config.json"
    fi
else
    echo "dotfiles: ssh-mcp-config.json already exists, skipping"
fi

# --- Copy skills (with skip-list) ---
if [[ -d "$XOOS_TMP/.ona/skills" ]]; then
    mkdir -p "$WORKSPACE_DIR/.ona/skills"
    for skill_dir in "$XOOS_TMP/.ona/skills"/*/; do
        skill_name="$(basename "$skill_dir")"

        # Check skip-list
        skip=false
        for s in "${SKIP_SKILLS[@]}"; do
            if [[ "$skill_name" == "$s" ]]; then
                skip=true
                break
            fi
        done
        if [[ "$skip" == "true" ]]; then
            echo "dotfiles: skipped skill $skill_name (in skip-list)"
            continue
        fi

        # Don't overwrite project-specific skills
        if [[ ! -d "$WORKSPACE_DIR/.ona/skills/$skill_name" ]]; then
            cp -r "$skill_dir" "$WORKSPACE_DIR/.ona/skills/$skill_name"
            echo "dotfiles: copied skill $skill_name"
        else
            echo "dotfiles: skill $skill_name already exists, skipping"
        fi
    done
fi

# --- Cleanup ---
rm -rf "$XOOS_TMP"

echo "dotfiles: done"
