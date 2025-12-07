ARG PG_VERSION=18
ARG BASE_IMAGE=ghcr.io/cloudnative-pg/postgresql:${PG_VERSION}-system-trixie

FROM ${BASE_IMAGE}

ARG PG_VERSION
ARG PG_BIGM_VERSION=1.2-20250903

USER root

# Install build dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    libicu-dev \
    postgresql-server-dev-${PG_VERSION} \
    && rm -rf /var/lib/apt/lists/*

# Build and install pg_bigm
RUN curl -sSL "https://github.com/pgbigm/pg_bigm/archive/refs/tags/v${PG_BIGM_VERSION}.tar.gz" \
    | tar xz -C /tmp \
    && cd /tmp/pg_bigm-${PG_BIGM_VERSION} \
    && make USE_PGXS=1 PG_CONFIG=/usr/bin/pg_config \
    && make USE_PGXS=1 PG_CONFIG=/usr/bin/pg_config install \
    && rm -rf /tmp/pg_bigm-${PG_BIGM_VERSION}

# Clean up build dependencies to reduce image size
RUN apt-get purge -y --auto-remove \
    build-essential \
    curl \
    libicu-dev \
    postgresql-server-dev-${PG_VERSION} \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

USER postgres
