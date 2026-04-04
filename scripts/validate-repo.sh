#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

required_paths=(
    "build.sh"
    "README.md"
    "Makefile"
    "scripts/common.sh"
    "scripts/build-current.sh"
    "scripts/build-branch.sh"
    "scripts/init-container-branch.sh"
    "scripts/new-container-branch.sh"
    "templates/container-branch/container/metadata.env"
    "templates/container-branch/container/Dockerfile"
    "templates/container-branch/container/Apptainer.def"
    "templates/container-branch/container/README.md"
)

for path in "${required_paths[@]}"; do
    [[ -e "$REPO_ROOT/$path" ]] || die "missing required path: $path"
done

bash -n \
    "$REPO_ROOT/build.sh" \
    "$REPO_ROOT/scripts/common.sh" \
    "$REPO_ROOT/scripts/build-current.sh" \
    "$REPO_ROOT/scripts/build-branch.sh" \
    "$REPO_ROOT/scripts/init-container-branch.sh" \
    "$REPO_ROOT/scripts/new-container-branch.sh" \
    "$REPO_ROOT/scripts/validate-repo.sh"

if has_container_metadata; then
    branch_paths=(
        "container/metadata.env"
        "container/Dockerfile"
        "container/Apptainer.def"
        "container/README.md"
        "container/files"
    )

    for path in "${branch_paths[@]}"; do
        [[ -e "$REPO_ROOT/$path" ]] || die "missing container branch path: $path"
    done

    load_metadata

    if grep -R -n '__[A-Z0-9_]\+__' "$REPO_ROOT/container" >/dev/null 2>&1; then
        die "container/ still contains unreplaced template placeholders"
    fi
fi

log "repository structure looks valid"
