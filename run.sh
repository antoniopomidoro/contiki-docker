#!/usr/bin/env bash
# Avvia il container. Senza argomenti apre una shell; con "cooja" avvia COOJA.
# Percorso del fork del corso: variabile CNG_PATH (default ~/nsds-contiki-ng).
CNG_PATH="${CNG_PATH:-$HOME/nsds-contiki-ng}"
if [ ! -d "$CNG_PATH" ]; then
    echo "Fork del corso non trovato in $CNG_PATH (imposta CNG_PATH)" >&2
    exit 1
fi
exec docker run --rm -ti --privileged \
    --sysctl net.ipv6.conf.all.disable_ipv6=0 \
    --mount type=bind,source="$CNG_PATH",destination=/home/user/contiki-ng \
    -e DISPLAY="$DISPLAY" \
    -e _JAVA_AWT_WM_NONREPARENTING=1 \
    -e _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true" \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    nsds-contiki32 "$@"
