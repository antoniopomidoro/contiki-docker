#!/usr/bin/env bash
# Starts the container with your Contiki-NG tree mounted at ~/contiki-ng.
#   ./run.sh          -> shell
#   ./run.sh cooja    -> COOJA
# Tree location: CNG_PATH environment variable (default: ~/contiki-ng).
CNG_PATH="${CNG_PATH:-$HOME/contiki-ng}"
if [ ! -d "$CNG_PATH" ]; then
    echo "Contiki-NG tree not found at $CNG_PATH (set CNG_PATH)" >&2
    exit 1
fi

# Linux / WSLg: local X11 socket. macOS: XQuartz reached over TCP (experimental).
DISPLAY_VAL="$DISPLAY"
X11_ARGS=(-v /tmp/.X11-unix:/tmp/.X11-unix)
if [ "$(uname -s)" = "Darwin" ]; then
    DISPLAY_VAL="host.docker.internal:0"
    X11_ARGS=()
fi

exec docker run --rm -ti --privileged \
    --sysctl net.ipv6.conf.all.disable_ipv6=0 \
    --mount type=bind,source="$CNG_PATH",destination=/home/user/contiki-ng \
    -e DISPLAY="$DISPLAY_VAL" \
    -e _JAVA_AWT_WM_NONREPARENTING=1 \
    -e _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true" \
    "${X11_ARGS[@]}" \
    contiki-docker "$@"
