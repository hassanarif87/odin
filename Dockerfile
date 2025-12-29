# ============================================================
# Stage 1: Build MUMPS + IPOPT from source
# ============================================================
FROM ubuntu:22.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive

ARG MUMPS_PREFIX=/opt/mumps
ARG IPOPT_PREFIX=/opt/ipopt
ARG IPOPT_VERSION=3.14.14

# ------------------------------------------------------------
# Build dependencies
# ------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    build-essential \
    gfortran \
    git \
    wget \
    curl \
    ca-certificates \
    pkg-config \
    libblas-dev \
    liblapack-dev \
    libmetis-dev \
    mpi-default-dev \
    mpi-default-bin \
    && rm -rf /var/lib/apt/lists/*

# ------------------------------------------------------------
# Build & install MUMPS
# ------------------------------------------------------------
WORKDIR /tmp

RUN git clone https://github.com/coin-or-tools/ThirdParty-Mumps.git && \
    cd ThirdParty-Mumps && \
    ./get.Mumps && \
    ./configure \
        --prefix=${MUMPS_PREFIX} \
        --enable-shared \
        --disable-static \
        --with-metis \
        --with-blas="-lblas" \
        --with-lapack="-llapack" && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    cd / && rm -rf /tmp/ThirdParty-Mumps

# ------------------------------------------------------------
# Build & install IPOPT
# ------------------------------------------------------------
WORKDIR /tmp

RUN git clone https://github.com/coin-or/Ipopt.git && \
    cd Ipopt && \
    git checkout releases/${IPOPT_VERSION} && \
    ./configure \
        --prefix=${IPOPT_PREFIX} \
        --enable-shared \
        --disable-static \
        --with-pic \
        --with-mumps \
        --with-mumps-incdir=${MUMPS_PREFIX}/include \
        --with-mumps-libdir=${MUMPS_PREFIX}/lib && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    cd / && rm -rf /tmp/Ipopt

# ============================================================
# Stage 2: Runtime + Bazel (no rebuilds)
# ============================================================
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

ARG MUMPS_PREFIX=/opt/mumps
ARG IPOPT_PREFIX=/opt/ipopt
ARG IPOPT_VERSION=3.14.14

# ------------------------------------------------------------
# Runtime dependencies only
# ------------------------------------------------------------
RUN apt-get update && apt-get install -y \
    libblas-dev \
    liblapack-dev \
    libmetis5 \
    libgfortran5 \
    libopenmpi3 \
    curl \
    ca-certificates \
    python3 \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# ------------------------------------------------------------
# Copy prebuilt libraries
# ------------------------------------------------------------
COPY --from=builder ${MUMPS_PREFIX} ${MUMPS_PREFIX}
COPY --from=builder ${IPOPT_PREFIX} ${IPOPT_PREFIX}

# ------------------------------------------------------------
# Install Bazel (via Bazelisk)
# ------------------------------------------------------------
RUN curl -L https://github.com/bazelbuild/bazelisk/releases/latest/download/bazelisk-linux-amd64 \
        -o /usr/local/bin/bazel && \
    chmod +x /usr/local/bin/bazel

    
ENV IPOPT_PREFIX=${IPOPT_PREFIX}
ENV IPOPT_VERSION=${IPOPT_VERSION}
ENV LD_LIBRARY_PATH=${IPOPT_PREFIX}/lib:${MUMPS_PREFIX}/lib:${LD_LIBRARY_PATH}

# ------------------------------------------------------------
# Workspace
# ------------------------------------------------------------
WORKDIR /odin

ENTRYPOINT ["/bin/bash", "-c"]