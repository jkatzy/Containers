#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

usage() {
    cat <<'EOF'
Usage:
  ./build.sh [docker|apptainer]
  ./build.sh --engine docker
  ./build.sh --engine apptainer --output dist/my-container.sif

Builds the current container branch using settings from container/metadata.env.
EOF
}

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
            die "unknown argument: $1"
            ;;
    esac
done

load_metadata

engine="${engine:-$DEFAULT_ENGINE}"

case "$engine" in
    docker)
        require_command docker

        dockerfile_path="$(path_from_repo "$DOCKERFILE_PATH")"
        context_path="$(path_from_repo "$DOCKER_BUILD_CONTEXT")"
        image_tag="${tag_override:-$IMAGE_TAG}"

        [[ -f "$dockerfile_path" ]] || die "missing Dockerfile at $DOCKERFILE_PATH"
        [[ -d "$context_path" ]] || die "missing Docker build context at $DOCKER_BUILD_CONTEXT"

        log "building Docker image '$image_tag' from branch '$(current_git_branch)'"
        docker build -f "$dockerfile_path" -t "$image_tag" "$context_path"
        ;;
    apptainer|singularity)
        apptainer_command="$(resolve_engine_command)"
        definition_path="$(path_from_repo "$APPTAINER_DEF_PATH")"
        output_path="${output_override:-$APPTAINER_IMAGE}"
        output_absolute_path="$(path_from_repo "$output_path")"

        [[ -f "$definition_path" ]] || die "missing Apptainer definition at $APPTAINER_DEF_PATH"
        mkdir -p "$(dirname "$output_absolute_path")"

        log "building Apptainer image '$output_path' from branch '$(current_git_branch)'"
        "$apptainer_command" build "$output_absolute_path" "$definition_path"
        ;;
    *)
        die "unsupported engine '$engine' (expected docker or apptainer)"
        ;;
esac
