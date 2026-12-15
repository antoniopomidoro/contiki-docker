# Contiki-NG del corso NSDS in un container a 32 bit (immagine nsds-contiki32).
# Uso: contiker            -> shell nel container
#      contiker cooja      -> avvia COOJA (prima: xhost +local:)
function contiker
    docker run --rm -ti --privileged \
        --sysctl net.ipv6.conf.all.disable_ipv6=0 \
        --mount type=bind,source=$HOME/Progetti/nsds-contiki-ng,destination=/home/user/contiki-ng \
        -e DISPLAY=$DISPLAY \
        -e _JAVA_AWT_WM_NONREPARENTING=1 \
        -e _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true" \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        nsds-contiki32 $argv
end
