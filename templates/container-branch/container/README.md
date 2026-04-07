# __CONTAINER_NAME__

This branch stores all files needed to build the `__CONTAINER_NAME__` container.

## Files

- `container/metadata.env`: default tags and output file names.
- `container/Dockerfile`: Docker build definition.
- `container/Apptainer.def`: Apptainer build definition.
- `container/files/`: extra files copied into the container image.

## Baseline tools

Every generated container includes `codex`, `vim`, `nvtop`, and `btop`.

## Build

From this branch:

```bash
./build.sh
./build.sh docker
./build.sh apptainer
```

From `main`:

```bash
./build.sh __CONTAINER_NAME__
./build.sh __CONTAINER_NAME__ apptainer
```

## Notes

Document the purpose of the container, package choices, and any runtime expectations here.
