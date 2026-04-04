#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

usage() {
    cat <<'EOF'
Usage:
  ./build.sh <branch> [docker|apptainer]
  ./build.sh --branch <branch> --engine docker
  ./build.sh --branch <branch> --engine apptainer --output dist/my-container.sif

Builds a container branch from main without switching your current checkout.
EOF
}

branch_name=""
engine=""
tag_override=""
output_override=""

while (($# > 0)); do
    case "$1" in
        docker|apptainer|singularity)
            [[ -z "$engine" ]] || die "engine already set"
            engine="$1"
            shift
            ;;
        --branch)
            [[ $# -ge 2 ]] || die "--branch requires a value"
            branch_name="$2"
            shift 2
            ;;
        --engine)
            [[ $# -ge 2 ]] || die "--engine requires a value"
            engine="$2"
            shift 2
            ;;
        --tag)
            [[ $# -ge 2 ]] || die "--tag requires a value"
            tag_override="$2"
            shift 2
            ;;
        --output)
            [[ $# -ge 2 ]] || die "--output requires a value"
            output_override="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ -z "$branch_name" ]]; then
                branch_name="$1"
                shift
                continue
            fi
            die "unknown argument: $1"
            ;;
    esac
done

[[ -n "$branch_name" ]] || die "branch name is required"
require_command git

branch_ref="$(resolve_branch_ref "$branch_name")"
worktree_root="$REPO_ROOT/.worktrees"
mkdir -p "$worktree_root"

safe_branch_name="${branch_name//\//-}"
worktree_path="$(mktemp -d "$worktree_root/${safe_branch_name}.XXXXXX")"

cleanup() {
    git -C "$REPO_ROOT" worktree remove --force "$worktree_path" >/dev/null 2>&1 || true
    rm -rf "$worktree_path"
}

trap cleanup EXIT

log "checking out '$branch_ref' into temporary worktree"
git -C "$REPO_ROOT" worktree add --detach "$worktree_path" "$branch_ref" >/dev/null

[[ -f "$worktree_path/container/metadata.env" ]] || die "branch '$branch_name' is missing container/metadata.env"

build_args=()
[[ -n "$engine" ]] && build_args+=(--engine "$engine")
[[ -n "$tag_override" ]] && build_args+=(--tag "$tag_override")
[[ -n "$output_override" ]] && build_args+=(--output "$output_override")

log "building branch '$branch_name'"
"$worktree_path/scripts/build-current.sh" "${build_args[@]}"
