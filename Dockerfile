# syntax=docker/dockerfile:1

# Stage 1: Frontend Build
FROM node:22-alpine AS js-builder

RUN apk add --no-cache git
RUN git config --global core.autocrlf input

RUN corepack enable

ENV YARN_HTTP_TIMEOUT=1000000
ENV NODE_OPTIONS="--dns-result-order=ipv4first --max-old-space-size=10240"
ENV NX_PARALLEL=1
ENV NX_DAEMON=false
ENV NODE_ENV=production

WORKDIR /tmp/grafana/frontend

# Copy frontend module
COPY frontend/ .

# Create symlink for yarn patches (yarn looks in parent directory)
RUN ln -s /tmp/grafana/frontend/.yarn /tmp/grafana/.yarn

# Install dependencies
RUN yarn install --no-immutable

# 1. Generate themes variables
RUN yarn nx run grafana:themes-generate

# 2. Build plugins
RUN yarn nx run-many -t build --projects='tag:scope:plugin'

# 3. Build main application via webpack directly to avoid nx overhead/interruption issues
RUN NODE_ENV=production ./node_modules/.bin/webpack --config scripts/webpack/webpack.prod.js

# Stage 2: Backend Build
FROM golang:1.23-alpine AS go-builder

RUN apk add --no-cache gcc g++ make git bash

WORKDIR /tmp/grafana/backend

# Copy backend module
COPY backend/ .
# Copy package.json from frontend for version information
COPY frontend/package.json .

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
COPY --from=go-builder /tmp/grafana/backend/bin/./* ./bin/

# Copy frontend public assets
COPY --from=js-builder /tmp/grafana/frontend/public ./public

# Copy configuration files
COPY backend/conf ./conf
RUN cp conf/sample.ini "$GF_PATHS_CONFIG" && \
    cp conf/ldap.toml /etc/grafana/ldap.toml

# Copy IoT provisioning (dashboards & datasources)
COPY iot-provisioning/datasources /etc/grafana/provisioning/datasources
COPY iot-provisioning/dashboards /etc/grafana/provisioning/dashboards

# Copy entrypoint script
COPY backend/packaging/docker/run.sh /run.sh
RUN chmod +x /run.sh

EXPOSE 3000

USER grafana
ENTRYPOINT [ "/run.sh" ]
