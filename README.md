# Contiki-NG + COOJA per NSDS in Docker

Ambiente per il modulo IoT di NSDS (fork del corso `nsds-contiki-ng`) senza la VM.

**Perché a 32 bit?** Il COOJA del fork è vecchio: i *Cooja mote* (caricati via JNI)
funzionano solo in un processo a 32 bit, ed è per questo che la VM del corso è a 32 bit.
L'immagine parte da `i386/ubuntu:18.04` con Java 8, ant, gcc, toolchain MSP430 e Mosquitto
(avviato in automatico, come nella VM).

## Requisiti
- **Linux**: Docker funzionante senza `sudo` (`docker run --rm hello-world`).
- **Windows**: Docker Desktop con backend WSL2, e **tutti i comandi da un terminale WSL**
  (es. Ubuntu), non da PowerShell. La grafica passa da WSLg (Windows 10/11 aggiornati).
  Clona tutto dentro WSL (`~/...`), non in `/mnt/c`: è molto più veloce.

## Setup (una volta)
```sh
# 1. Fork del corso, con i submodule (COOJA e MSPSim sono submodule!)
git clone https://bitbucket.org/neslabpolimi/nsds-contiki-ng.git ~/nsds-contiki-ng
cd ~/nsds-contiki-ng
git submodule update --init --recursive

# 2. Questa repo + build dell'immagine (qualche minuto)
git clone <URL-di-questa-repo> ~/contiki-docker
cd ~/contiki-docker
./build.sh
```
Se il fork l'hai clonato altrove: `export CNG_PATH=/percorso/del/fork`.

## Uso
```sh
./run.sh            # shell nel container, in ~/contiki-ng (= il tuo fork)
./run.sh cooja      # avvia COOJA
```
Su Linux, prima di COOJA (una volta per sessione): `xhost +local:`
(su Arch/CachyOS: `sudo pacman -S xorg-xhost`). Su WSLg di solito non serve.

I sorgenti restano sul tuo disco: modifichi con il tuo editor, compili nel container.
Il container è usa-e-getta (`--rm`): tutto ciò che è fuori da `~/contiki-ng` sparisce all'uscita.

## Test
```sh
./run.sh
cd examples/hello-world && make TARGET=native && ./hello-world.native   # Ctrl-C per uscire
```
In COOJA: *File → New simulation → Create*, poi *Motes → Add motes → Create new mote type →
Cooja mote*, sorgente `examples/hello-world/hello-world.c`, *Compile → Create*, 2 nodi, *Start*.
Nel *Mote output* deve comparire `Hello, world`.

## Problemi noti
| Sintomo | Causa / soluzione |
|---|---|
| `Unable to find image 'nsds-contiki32'` | non hai ancora fatto `./build.sh` |
| `Can't connect to X11` | manca `xhost +local:` o `DISPLAY` è vuota |
| finestra di COOJA grigia/vuota | window manager a tiling: già gestito con `_JAVA_AWT_WM_NONREPARENTING=1` |
| crash dei Cooja mote dopo aver usato un'altra immagine | resti compilati a 64 bit: `rm -rf tools/cooja/build tools/cooja/dist examples/*/obj_*` nel fork |
| `Failed to open tun device` su `native` | normale senza root; per la rete usa `sudo` |
