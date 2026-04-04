FROM __DOCKER_BASE__

ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        bash \
        ca-certificates \
        curl \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

COPY container/files/ /opt/container-assets/

CMD ["/bin/bash"]
