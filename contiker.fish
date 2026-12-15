# Contiki-NG del corso NSDS in un container a 32 bit (immagine nsds-contiki32).
# Installazione: cp contiker.fish ~/.config/fish/functions/
# Percorso del fork: variabile CNG_PATH (default ~/nsds-contiki-ng).
# Uso: contiker            -> shell nel container
#      contiker cooja      -> avvia COOJA (prima: xhost +local:)
function contiker
    set -q CNG_PATH; or set -l CNG_PATH $HOME/nsds-contiki-ng
    if not test -d $CNG_PATH
        echo "Fork del corso non trovato in $CNG_PATH (imposta CNG_PATH)" >&2
        return 1
    end
    docker run --rm -ti --privileged \
        --sysctl net.ipv6.conf.all.disable_ipv6=0 \
        --mount type=bind,source=$CNG_PATH,destination=/home/user/contiki-ng \
        -e DISPLAY=$DISPLAY \
        -e _JAVA_AWT_WM_NONREPARENTING=1 \
        -e _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true" \
        -v /tmp/.X11-unix:/tmp/.X11-unix \
        nsds-contiki32 $argv
end
