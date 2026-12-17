# contiki-docker

A 32-bit Docker environment to build and simulate **Contiki-NG v4.x-era trees** whose COOJA
is the old, ant-based one, **Cooja motes included**, without a dedicated virtual machine.

It was made for a university course that ships its own Contiki-NG fork together with a 32-bit
VM, but it works with any tree of that generation: you mount your tree, the container brings
the toolchain.

## Why 32-bit

Old COOJA versions run *Cooja motes* by compiling your C code into a shared library and loading
it into the JVM through JNI. To read and write the motes' memory, COOJA computes the offset
between the library's addresses and its own memory model on **32 bits**. In a 64-bit JVM those
addresses do not fit: the offset is wrong, mote creation fails with
`java.lang.NegativeArraySizeException`, and starting the simulation crashes the JVM with a
`SIGSEGV` in native code.

Newer Contiki-NG releases (Gradle-based COOJA) fixed this and can use the official
[`contiker/contiki-ng`](https://hub.docker.com/r/contiker/contiki-ng) image. Old trees cannot:
they also need **Java 8**, since newer JDKs removed `javax.xml.bind` and Nashorn, which old
COOJA uses.

This image is based on `i386/ubuntu:18.04` and contains:

- gcc and make, for the `native` and `cooja` targets;
- OpenJDK 8 and ant, for COOJA;
- the MSP430 toolchain (`gcc-msp430` 4.6.3), for Sky motes;
- the Mosquitto MQTT broker, started automatically, plus `mosquitto_pub` / `mosquitto_sub`.

## Requirements

- **Linux**: Docker usable without `sudo` (check with `docker run --rm hello-world`) and an X11
  server, or XWayland on Wayland desktops.
- **Windows**: Docker Desktop with the WSL2 backend. Run **every command from a WSL shell**
  (e.g. Ubuntu), not from PowerShell: the GUI is displayed through WSLg. Keep your files inside
  the WSL filesystem (`~/...`); building from `/mnt/c` is much slower.
- **macOS** (experimental, untested): Docker Desktop and [XQuartz](https://www.xquartz.org/).
  See [macOS](#macos-experimental) below.

## Setup

```sh
# 1. Your Contiki-NG tree, with its submodules (COOJA and MSPSim are submodules)
git clone <your-contiki-ng-repo> ~/contiki-ng
cd ~/contiki-ng
git submodule update --init --recursive

# 2. This repository, then build the image (a few minutes)
git clone https://github.com/antoniopomidoro/contiki-docker.git ~/contiki-docker
cd ~/contiki-docker
./build.sh
```

`build.sh` passes your UID/GID to the image, so the files compiled inside the container stay
owned by you.

If your tree is not in `~/contiki-ng`, set `CNG_PATH`:

```sh
export CNG_PATH=/path/to/your/tree         # bash/zsh
set -Ux CNG_PATH /path/to/your/tree        # fish (persistent)
```

## Usage

```sh
./run.sh            # shell inside the container, in ~/contiki-ng (your tree)
./run.sh cooja      # build and start COOJA
```

On Linux, allow local clients to use your display first (once per session):

```sh
xhost +local:
```

The `xhost` command is in the `xorg-xhost` package on Arch-based distributions and in
`x11-xserver-utils` on Debian/Ubuntu. WSLg usually does not need it.

**fish** users can install the equivalent function and use `contiker` / `contiker cooja`:

```fish
cp contiker.fish ~/.config/fish/functions/
```

Your sources stay on the host: edit them with your usual editor, build and simulate in the
container. The container is disposable (`--rm`): anything outside `~/contiki-ng` is lost on exit.

The container runs with `--privileged` so that the border router (`tunslip6`) can create its
`tun` interface. The user inside is `user`, with passwordless `sudo`.

## macOS (experimental)

> Not tested yet. If you try it, please open an issue with the result.

macOS has no X server, so COOJA's window goes through **XQuartz** over TCP. `run.sh` and
`contiker.fish` detect macOS and set `DISPLAY=host.docker.internal:0` automatically.

1. Install XQuartz, open it, go to *Settings → Security*, enable **Allow connections from
   network clients**, then quit and reopen XQuartz.
2. Allow the container to connect (once per XQuartz session), from a macOS terminal:
   ```sh
   xhost +127.0.0.1
   ```
   If `xhost` is not found, use `/opt/X11/bin/xhost`.
3. Build and run as on Linux: `./build.sh`, then `./run.sh cooja`.

What to expect:

- **Intel Macs**: Docker Desktop runs an x86-64 Linux VM, so the 32-bit image runs natively.
  This should behave like Linux.
- **Apple Silicon (M1 and later)**: Rosetta only speeds up `amd64` containers, not `i386` ones,
  so this image runs under QEMU software emulation. Expect it to be **very slow** (building
  COOJA can take a long time) and possibly unstable; a native ARM setup is not possible with old
  COOJA, since Cooja motes need a 32-bit x86 JVM.

## Quick test

```sh
./run.sh
cd examples/hello-world && make TARGET=native && ./hello-world.native   # Ctrl-C to stop
```

Then in COOJA: *File → New simulation → Create*; *Motes → Add motes → Create new mote type →
Cooja mote*; pick `examples/hello-world/hello-world.c`; *Compile → Create*; add 2 motes;
*Start*. `Hello, world` should appear in the *Mote output* window.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| `Unable to find image 'contiki-docker'` | the image is not built yet: run `./build.sh` |
| `Can't connect to X11 window server` | Linux: run `xhost +local:` and check that `DISPLAY` is set. macOS: check that XQuartz is running, accepts network clients, and that you ran `xhost +127.0.0.1` |
| COOJA window is grey or empty | tiling window manager; already handled with `_JAVA_AWT_WM_NONREPARENTING=1` |
| Cooja motes crash after using another image or a 64-bit setup | stale 64-bit build output: in your tree, `rm -rf tools/cooja/build tools/cooja/dist examples/*/obj_*` |
| `Failed to open tun device` with `TARGET=native` | expected without root; use `sudo` if you need networking |
| Sky mote build problems | the MSP430 toolchain is gcc 4.6.3, older than the 4.7.2 recommended by Contiki-NG |

## Status

| Platform | Status |
|---|---|
| Linux (Arch-based: CachyOS, Hyprland) | tested, Cooja motes included |
| Windows (WSL2 + WSLg) | expected to work, not tested yet |
| macOS Intel (XQuartz) | experimental, not tested yet |
| macOS Apple Silicon | experimental, emulated through QEMU: very slow |

Issues and pull requests are welcome, especially reports from Windows and macOS.

## License

The files in this repository are released under the [MIT License](LICENSE).

The software installed in the image is not part of this repository and keeps its own licenses:
[Contiki-NG](https://github.com/contiki-ng/contiki-ng) and COOJA are released under the
3-clause BSD license, and the Ubuntu packages (OpenJDK, gcc, the MSP430 toolchain, Mosquitto,
...) are downloaded from Ubuntu's official archives at build time, each under its own license.
