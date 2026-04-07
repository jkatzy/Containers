# autoresearch

This branch packages the local `autoresearch` project into a CUDA-enabled Ubuntu 24.04 container.

## Included software

- Ubuntu 24.04 via `nvidia/cuda:12.8.1-cudnn-devel-ubuntu24.04`
- Python 3 with `uv`
- Baseline CLI tools: `codex`, `vim`, `nvtop`, `btop`
- The vendored `autoresearch` project under `/opt/autoresearch`
- Locked project dependencies from `uv.lock`
- Extra ML convenience packages: `ipykernel`, `jupyterlab`, `scikit-learn`, `seaborn`, `tqdm`

## Build

From this branch:

```bash
./build.sh
./build.sh docker
./build.sh apptainer
```

From `main`:

```bash
./build.sh autoresearch
./build.sh autoresearch apptainer
```

## Runtime

The working directory is `/opt/autoresearch`, and the project virtual environment is already on `PATH`.

Examples:

```bash
python train.py
python prepare.py
jupyter lab --ip 0.0.0.0 --no-browser
```

## Source snapshot

The repository contents are vendored into `container/files/autoresearch/` from:

`/home/jonathan/Documents/PhD/Vibe/autoresearch/autoresearch`
