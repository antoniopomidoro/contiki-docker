#!/usr/bin/env bash
# Builds the contiki-docker image with your UID/GID, so that files
# compiled inside the container stay owned by you.
cd "$(dirname "$0")"
exec docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" -t contiki-docker .
