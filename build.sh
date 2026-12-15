#!/usr/bin/env bash
# Costruisce l'immagine nsds-contiki32 con il tuo UID/GID,
# così i file compilati nel container restano tuoi.
cd "$(dirname "$0")"
exec docker build --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" -t nsds-contiki32 .
