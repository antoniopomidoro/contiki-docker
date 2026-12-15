#!/bin/bash
# Parte come root: avvia Mosquitto (come fa la VM al boot), poi passa a "user".
mosquitto -d >/dev/null 2>&1 || echo "[entrypoint] Mosquitto non è partito"
cd /home/user/contiki-ng 2>/dev/null || cd /home/user
exec runuser -u user -- "$@"
