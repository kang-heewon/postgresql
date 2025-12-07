ARG PG_VERSION=18
ARG BASE_IMAGE=ghcr.io/cloudnative-pg/postgresql:${PG_VERSION}-system-trixie

# Build stage
FROM ${BASE_IMAGE} AS builder

ARG PG_VERSION
ARG PG_BIGM_VERSION=1.2-20250903

USER root

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    libicu-dev \
    postgresql-server-dev-${PG_VERSION} \
    && curl -sSL "https://github.com/pgbigm/pg_bigm/archive/refs/tags/v${PG_BIGM_VERSION}.tar.gz" \
    | tar xz -C /tmp \
    && cd /tmp/pg_bigm-${PG_BIGM_VERSION} \
    && make USE_PGXS=1 PG_CONFIG=/usr/bin/pg_config \
    && make USE_PGXS=1 PG_CONFIG=/usr/bin/pg_config install \
    && rm -rf /tmp/pg_bigm-${PG_BIGM_VERSION} \
    && rm -rf /var/lib/apt/lists/*

# Final image
FROM ${BASE_IMAGE}

ARG PG_VERSION

COPY --from=builder /usr/lib/postgresql/${PG_VERSION}/lib/pg_bigm.so \
    /usr/lib/postgresql/${PG_VERSION}/lib/
COPY --from=builder /usr/share/postgresql/${PG_VERSION}/extension/pg_bigm* \
    /usr/share/postgresql/${PG_VERSION}/extension/

USER postgres
