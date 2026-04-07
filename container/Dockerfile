FROM nvidia/cuda:12.8.1-cudnn-devel-ubuntu24.04

ARG DEBIAN_FRONTEND=noninteractive

ENV UV_LINK_MODE=copy
ENV UV_PROJECT_ENVIRONMENT=/opt/autoresearch/.venv
ENV VIRTUAL_ENV=/opt/autoresearch/.venv
ENV PATH=/opt/autoresearch/.venv/bin:/root/.local/bin:${PATH}

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        btop \
        build-essential \
        ca-certificates \
        curl \
        git \
        nodejs \
        npm \
        ninja-build \
        nvtop \
        pkg-config \
        python3 \
        python3-dev \
        python3-pip \
        python3-venv \
        vim \
    && npm install -g @openai/codex \
    && npm cache clean --force \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh

WORKDIR /opt/autoresearch

COPY container/files/autoresearch/ /opt/autoresearch/

RUN uv sync --python python3 --frozen \
    && uv pip install --python /opt/autoresearch/.venv/bin/python \
        ipykernel \
        jupyterlab \
        scikit-learn \
        seaborn \
        tqdm

WORKDIR /opt/autoresearch

CMD ["/bin/bash"]
