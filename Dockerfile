# syntax=docker/dockerfile:1

# Stage 1: Frontend Build
FROM node:22-alpine AS js-builder

RUN apk add --no-cache git
RUN corepack enable

ENV YARN_HTTP_TIMEOUT=1000000
ENV NODE_OPTIONS="--dns-result-order=ipv4first --max-old-space-size=8192"
ENV NX_PARALLEL=1
ENV NODE_ENV=production

WORKDIR /tmp/grafana

# Copy everything from grafana directory to ensure workspace integrity
COPY grafana/ .

# Install dependencies
RUN yarn install

# Build frontend
RUN yarn build

# Stage 2: Backend Build
FROM golang:1.25-alpine AS go-builder

RUN apk add --no-cache gcc g++ make git bash

WORKDIR /tmp/grafana

# Copy everything from grafana directory
COPY grafana/ .

# Download dependencies
RUN go mod download

# Build the main grafana binary
RUN make build-go

# Stage 3: Final Image
FROM alpine:3.23.0

LABEL maintainer="Grafana Labs <hello@grafana.com>"

ARG GF_UID="472"
ARG GF_GID="0"

ENV PATH="/usr/share/grafana/bin:$PATH" \
    GF_PATHS_CONFIG="/etc/grafana/grafana.ini" \
    GF_PATHS_DATA="/var/lib/grafana" \
    GF_PATHS_HOME="/usr/share/grafana" \
    GF_PATHS_LOGS="/var/log/grafana" \
    GF_PATHS_PLUGINS="/var/lib/grafana/plugins" \
    GF_PATHS_PROVISIONING="/etc/grafana/provisioning"

WORKDIR $GF_PATHS_HOME

RUN apk add --no-cache ca-certificates bash curl tzdata musl-utils

# Create necessary directories and user
RUN if [ ! $(getent group "$GF_GID") ]; then \
      addgroup -S -g "$GF_GID" grafana; \
    fi && \
    GF_GID_NAME=$(getent group "$GF_GID" | cut -d: -f1) && \
    adduser -S -u "$GF_UID" -G "$GF_GID_NAME" grafana && \
    mkdir -p "$GF_PATHS_PROVISIONING/datasources" \
             "$GF_PATHS_PROVISIONING/dashboards" \
             "$GF_PATHS_PROVISIONING/notifiers" \
             "$GF_PATHS_PROVISIONING/plugins" \
             "$GF_PATHS_PROVISIONING/access-control" \
             "$GF_PATHS_PROVISIONING/alerting" \
             "$GF_PATHS_LOGS" \
             "$GF_PATHS_PLUGINS" \
             "$GF_PATHS_DATA" && \
    chown -R grafana:"$GF_GID_NAME" "$GF_PATHS_DATA" "$GF_PATHS_LOGS" "$GF_PATHS_PLUGINS" "$GF_PATHS_PROVISIONING" && \
    chmod -R 777 "$GF_PATHS_DATA" "$GF_PATHS_LOGS" "$GF_PATHS_PLUGINS" "$GF_PATHS_PROVISIONING"

# Copy binaries
# make build-go usually puts binaries in ./bin/
COPY --from=go-builder /tmp/grafana/bin/./* ./bin/

# Copy frontend public assets
COPY --from=js-builder /tmp/grafana/public ./public

# Copy configuration files
COPY grafana/conf ./conf
RUN cp conf/sample.ini "$GF_PATHS_CONFIG" && \
    cp conf/ldap.toml /etc/grafana/ldap.toml

# Copy entrypoint script
COPY grafana/packaging/docker/run.sh /run.sh
RUN chmod +x /run.sh

EXPOSE 3000

USER grafana
ENTRYPOINT [ "/run.sh" ]
