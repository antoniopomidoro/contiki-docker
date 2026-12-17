#!/bin/bash
# Runs as root: start the Mosquitto MQTT broker, then drop to "user".
mosquitto -d >/dev/null 2>&1 || echo "[entrypoint] Mosquitto failed to start" >&2
cd /home/user/contiki-ng 2>/dev/null || cd /home/user
exec runuser -u user -- "$@"
