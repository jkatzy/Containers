SHELL := bash

.PHONY: help build new init validate

help:
	@printf '%s\n' \
		'Targets:' \
		'  make build ARGS="my-container docker"   Build a container branch from main' \
		'  make build ARGS="apptainer"             Build the current container branch' \
		'  make new NAME=my-container              Create and initialize a container branch' \
		'  make init NAME=my-container             Initialize the current branch as a container branch' \
		'  make validate                           Validate repo structure and scripts'

build:
	@./build.sh $(ARGS)

new:
	@if [[ -z "$(NAME)" ]]; then \
		printf 'NAME is required\n' >&2; \
		exit 1; \
	fi
	@./scripts/new-container-branch.sh --name "$(NAME)" $(ARGS)

init:
	@./scripts/init-container-branch.sh $(if $(NAME),--name "$(NAME)") $(ARGS)

validate:
	@./scripts/validate-repo.sh
