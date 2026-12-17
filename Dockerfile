# 32-bit build and simulation environment for Contiki-NG v4.x-era trees
# whose COOJA is the old ant-based one. Its "Cooja motes" (native code loaded
# through JNI) compute memory addresses on 32 bits, so they only work inside
# a 32-bit JVM: on a 64-bit host they crash.
FROM --platform=linux/386 i386/ubuntu:18.04

# UID/GID of the host user, so that files created in the container
# (build output, obj_* folders, ...) stay owned by you on the host.
ARG UID=1000
ARG GID=1000
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential make git ca-certificates \
        openjdk-8-jdk ant \
        gcc-msp430 msp430-libc binutils-msp430 msp430mcu srecord \
        mosquitto mosquitto-clients \
        net-tools iproute2 iputils-ping python3 sudo \
        fonts-dejavu-core libxtst6 libxrender1 libxi6 \
    && rm -rf /var/lib/apt/lists/*

ENV JAVA_HOME=/usr/lib/jvm/java-8-openjdk-i386

# Unprivileged "user" with passwordless sudo (tunslip6, used by the
# border router, needs root).
# (On macOS the GID is usually 20, which already exists in Ubuntu: reuse it.)
RUN (getent group ${GID} >/dev/null || groupadd -g ${GID} user) \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash user \
    && echo 'user ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/user \
    && chmod 0440 /etc/sudoers.d/user

# Shortcut: "cooja" builds and starts the simulator of the mounted tree
RUN printf '#!/bin/sh\ncd /home/user/contiki-ng/tools/cooja && exec ant run\n' > /usr/local/bin/cooja \
    && chmod +x /usr/local/bin/cooja

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /home/user/contiki-ng
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
