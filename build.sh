#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -f "$SCRIPT_DIR/container/metadata.env" ]]; then
    if (($# == 0)); then
        exec "$SCRIPT_DIR/scripts/build-current.sh" "$@"
    fi

    case "$1" in
        docker|apptainer|singularity|--engine|--tag|--output|-h|--help)
            exec "$SCRIPT_DIR/scripts/build-current.sh" "$@"
            ;;
    esac
fi

exec "$SCRIPT_DIR/scripts/build-branch.sh" "$@"
