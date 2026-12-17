# fish equivalent of run.sh.
# Install: cp contiker.fish ~/.config/fish/functions/
# Tree location: CNG_PATH variable (default: ~/contiki-ng).
#   contiker          -> shell
#   contiker cooja    -> COOJA
function contiker
    set -q CNG_PATH; or set -l CNG_PATH $HOME/contiki-ng
    if not test -d $CNG_PATH
        echo "Contiki-NG tree not found at $CNG_PATH (set CNG_PATH)" >&2
        return 1
    end

    # Linux / WSLg: local X11 socket. macOS: XQuartz over TCP (experimental).
    set -l display $DISPLAY
    set -l x11 -v /tmp/.X11-unix:/tmp/.X11-unix
    if test (uname -s) = Darwin
        set display host.docker.internal:0
        set x11
    end

    docker run --rm -ti --privileged \
        --sysctl net.ipv6.conf.all.disable_ipv6=0 \
        --mount type=bind,source=$CNG_PATH,destination=/home/user/contiki-ng \
        -e DISPLAY=$display \
        -e _JAVA_AWT_WM_NONREPARENTING=1 \
        -e _JAVA_OPTIONS="-Dawt.useSystemAAFontSettings=on -Dswing.aatext=true" \
        $x11 \
        contiki-docker $argv
end
