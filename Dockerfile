# syntax=docker/dockerfile:1.7

ARG UBUNTU_VERSION=22.04
ARG BASE_IMAGE=ghcr.io/securelayer-labs/base-ubuntu:${UBUNTU_VERSION}
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="SecureLayer Labs NGINX"
LABEL org.opencontainers.image.description="NGINX on top of SecureLayer Labs base-ubuntu"
LABEL org.opencontainers.image.source="https://github.com/SecureLayer-Labs/nginx"
LABEL org.opencontainers.image.licenses="Apache-2.0"

ENV DEBIAN_FRONTEND=noninteractive

# Install nginx with minimal extras
RUN apt-get update \
 && apt-get install -y --no-install-recommends nginx \
 && rm -rf /var/lib/apt/lists/*

# Make runtime dirs writable by non-root (UID 10001 from base)
RUN mkdir -p /var/cache/nginx /var/run/nginx /var/log/nginx \
 && chown -R 10001:0 /var/cache/nginx /var/run/nginx /var/log/nginx \
 && chmod -R g=u /var/cache/nginx /var/run/nginx /var/log/nginx

# Default nginx config: run in foreground, listen on 8080 (non-root)
RUN sed -i 's/listen 80 default_server;/listen 8080 default_server;/' /etc/nginx/sites-available/default \
 && sed -i 's/listen \[::\]:80 default_server;/listen [::]:8080 default_server;/' /etc/nginx/sites-available/default \
 && sed -i 's/user www-data;/user app;/' /etc/nginx/nginx.conf \
 && grep -q "daemon off;" /etc/nginx/nginx.conf || echo "\ndaemon off;" >> /etc/nginx/nginx.conf

EXPOSE 8080

USER 10001

# tini is already ENTRYPOINT in base-ubuntu
CMD ["nginx", "-g", "daemon off;"]
