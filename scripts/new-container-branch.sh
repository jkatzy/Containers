#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

usage() {
    cat <<'EOF'
Usage:
  ./scripts/new-container-branch.sh --name <container-name>
  ./scripts/new-container-branch.sh --name gpu-python --docker-from nvidia/cuda:12.4.1-base-ubuntu22.04

Creates a new branch from main and initializes it with container files.
EOF
}

container_name=""
base_branch="main"
docker_from="ubuntu:22.04"
apptainer_bootstrap="docker"
apptainer_from=""

while (($# > 0)); do
    case "$1" in
        --name)
            [[ $# -ge 2 ]] || die "--name requires a value"
            container_name="$2"
            shift 2
            ;;
        --base-branch)
            [[ $# -ge 2 ]] || die "--base-branch requires a value"
            base_branch="$2"
            shift 2
            ;;
        --docker-from)
            [[ $# -ge 2 ]] || die "--docker-from requires a value"
            docker_from="$2"
            shift 2
            ;;
        --apptainer-bootstrap)
            [[ $# -ge 2 ]] || die "--apptainer-bootstrap requires a value"
            apptainer_bootstrap="$2"
            shift 2
            ;;
        --apptainer-from)
            [[ $# -ge 2 ]] || die "--apptainer-from requires a value"
            apptainer_from="$2"
            shift 2
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            if [[ -z "$container_name" ]]; then
                container_name="$1"
                shift
                continue
            fi
            die "unknown argument: $1"
            ;;
    esac
done

[[ -n "$container_name" ]] || die "container name is required"

require_command git
require_head_commit
require_clean_tree

git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$base_branch" \
    || die "base branch '$base_branch' does not exist locally"

if git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$container_name"; then
    die "branch '$container_name' already exists"
fi

apptainer_from="${apptainer_from:-$docker_from}"

git -C "$REPO_ROOT" switch "$base_branch" >/dev/null
git -C "$REPO_ROOT" switch -c "$container_name" >/dev/null

"$SCRIPT_DIR/init-container-branch.sh" \
    --name "$container_name" \
    --docker-from "$docker_from" \
    --apptainer-bootstrap "$apptainer_bootstrap" \
    --apptainer-from "$apptainer_from"

log "branch '$container_name' is ready"
log "review the generated files in container/ and commit when ready"
