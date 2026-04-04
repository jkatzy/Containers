#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log() {
    printf '[containers] %s\n' "$*"
}

die() {
    printf '[containers] error: %s\n' "$*" >&2
    exit 1
}

require_command() {
    local command_name="${1:?missing command name}"
    command -v "$command_name" >/dev/null 2>&1 || die "required command not found: $command_name"
}

repo_root() {
    printf '%s\n' "$REPO_ROOT"
}

path_from_repo() {
    local path_value="${1:?missing path}"

    if [[ "$path_value" = /* ]]; then
        printf '%s\n' "$path_value"
        return
    fi

    printf '%s/%s\n' "$REPO_ROOT" "$path_value"
}

template_dir() {
    printf '%s\n' "$REPO_ROOT/templates/container-branch"
}

current_git_branch() {
    git -C "$REPO_ROOT" rev-parse --abbrev-ref HEAD
}

has_container_metadata() {
    [[ -f "$REPO_ROOT/container/metadata.env" ]]
}

load_metadata() {
    local metadata_file="$REPO_ROOT/container/metadata.env"

    [[ -f "$metadata_file" ]] || die "missing $metadata_file"
    # shellcheck disable=SC1090
    source "$metadata_file"

    : "${CONTAINER_NAME:?CONTAINER_NAME is required in container/metadata.env}"

    DEFAULT_ENGINE="${DEFAULT_ENGINE:-docker}"
    IMAGE_TAG="${IMAGE_TAG:-${CONTAINER_NAME}:latest}"
    APPTAINER_IMAGE="${APPTAINER_IMAGE:-dist/${CONTAINER_NAME}.sif}"
    DOCKERFILE_PATH="${DOCKERFILE_PATH:-container/Dockerfile}"
    APPTAINER_DEF_PATH="${APPTAINER_DEF_PATH:-container/Apptainer.def}"
    DOCKER_BUILD_CONTEXT="${DOCKER_BUILD_CONTEXT:-.}"
}

resolve_engine_command() {
    if command -v apptainer >/dev/null 2>&1; then
        printf 'apptainer\n'
        return
    fi

    if command -v singularity >/dev/null 2>&1; then
        printf 'singularity\n'
        return
    fi

    die "apptainer or singularity is required for Apptainer builds"
}

require_head_commit() {
    git -C "$REPO_ROOT" rev-parse --verify HEAD >/dev/null 2>&1 \
        || die "this operation needs at least one commit on main; commit the scaffold first"
}

require_clean_tree() {
    git -C "$REPO_ROOT" diff --quiet --no-ext-diff \
        || die "working tree has unstaged changes"
    git -C "$REPO_ROOT" diff --cached --quiet --no-ext-diff \
        || die "working tree has staged but uncommitted changes"
    [[ -z "$(git -C "$REPO_ROOT" ls-files --others --exclude-standard)" ]] \
        || die "working tree has untracked files"
}

resolve_branch_ref() {
    local branch_name="${1:?missing branch name}"

    if git -C "$REPO_ROOT" show-ref --verify --quiet "refs/heads/$branch_name"; then
        printf '%s\n' "$branch_name"
        return
    fi

    if git -C "$REPO_ROOT" show-ref --verify --quiet "refs/remotes/origin/$branch_name"; then
        printf 'origin/%s\n' "$branch_name"
        return
    fi

    die "could not find branch '$branch_name'"
}
