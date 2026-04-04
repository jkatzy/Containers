#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

usage() {
    cat <<'EOF'
Usage:
  ./scripts/init-container-branch.sh [--name <container-name>]
  ./scripts/init-container-branch.sh --name gpu-python --docker-from nvidia/cuda:12.4.1-base-ubuntu22.04

Initializes the current branch as a container branch by creating container/.
EOF
}

container_name=""
docker_from="ubuntu:22.04"
apptainer_bootstrap="docker"
apptainer_from=""
force="false"

while (($# > 0)); do
    case "$1" in
        --name)
            [[ $# -ge 2 ]] || die "--name requires a value"
            container_name="$2"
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
        --force)
            force="true"
            shift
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

container_name="${container_name:-$(current_git_branch)}"
apptainer_from="${apptainer_from:-$docker_from}"

[[ "$container_name" =~ ^[A-Za-z0-9._/-]+$ ]] \
    || die "container name '$container_name' contains unsupported characters"

container_dir="$REPO_ROOT/container"
template_root="$(template_dir)"

[[ -d "$template_root/container" ]] || die "missing template directory at $template_root/container"

if [[ -e "$container_dir" && "$force" != "true" ]]; then
    die "container/ already exists; use --force to replace it"
fi

if [[ -e "$container_dir" ]]; then
    rm -rf "$container_dir"
fi

cp -R "$template_root/container" "$container_dir"

for file in \
    "$container_dir/metadata.env" \
    "$container_dir/Dockerfile" \
    "$container_dir/Apptainer.def" \
    "$container_dir/README.md"; do
    sed -i \
        -e "s|__CONTAINER_NAME__|$container_name|g" \
        -e "s|__DOCKER_BASE__|$docker_from|g" \
        -e "s|__APPTAINER_BOOTSTRAP__|$apptainer_bootstrap|g" \
        -e "s|__APPTAINER_FROM__|$apptainer_from|g" \
        "$file"
done

log "initialized branch '$(current_git_branch)' as container '$container_name'"
log "edit container/metadata.env, container/Dockerfile, and container/Apptainer.def to customize the build"
