# Research Container Workflow

This repository uses a branch-per-container model:

- `main` contains the shared workflow, templates, and automation used by every container.
- Each container lives on its own branch and keeps all container-specific files under `container/`.
- The same root `build.sh` works everywhere: on `main` it builds a named container branch, and on a container branch it builds the current container.

## Repository layout

On `main`:

- `build.sh`: entrypoint that dispatches to the right build mode.
- `scripts/`: shared automation for branch creation, building, and validation.
- `templates/container-branch/`: files copied into each new container branch.
- `.github/workflows/validate.yml`: lightweight CI to keep the structure consistent.

On a container branch:

- `container/metadata.env`: branch-specific metadata and default output names.
- `container/Dockerfile`: Docker build definition.
- `container/Apptainer.def`: Apptainer build definition.
- `container/README.md`: notes about the purpose and contents of the container.
- `container/files/`: extra files copied into the image if needed.

All container branches inherit a small default toolset: `codex`, `vim`, `nvtop`, and `btop`.

## Quick start

1. Commit the scaffold on `main`.
2. Create a new container branch:

   ```bash
   ./scripts/new-container-branch.sh --name ubuntu-22.04-base
   ```

3. Edit the files under `container/` on that branch.
4. Build from the container branch itself:

   ```bash
   ./build.sh
   ```

5. Or build the branch from `main` without checking it out:

   ```bash
   ./build.sh ubuntu-22.04-base
   ```

## Build commands

From `main`:

```bash
./build.sh <branch> [docker|apptainer]
```

Examples:

```bash
./build.sh ubuntu-22.04-base
./build.sh ubuntu-22.04-base apptainer
./build.sh --branch ubuntu-22.04-base --engine docker
```

From a container branch:

```bash
./build.sh
./build.sh docker
./build.sh apptainer
```

Defaults come from `container/metadata.env`, and you can override them with `--tag` or `--output`.

## Updating container branches

When `main` changes, update a container branch with a normal merge or rebase:

```bash
git switch my-container
git merge main
```

That keeps the shared build scripts in sync while leaving the branch-specific `container/` directory intact.
