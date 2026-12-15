# Contiki-NG + COOJA per il fork del corso NSDS, in un ambiente a 32 bit
# come la VM del corso: il COOJA vecchio del fork fa funzionare i
# "COOJA mote" (JNI) solo in un processo a 32 bit.
FROM --platform=linux/386 i386/ubuntu:18.04

# UID/GID del tuo utente su CachyOS, così i file creati nel container
# (build, obj_cooja, ...) restano tuoi anche fuori.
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

# Utente "user" come nella VM, con sudo senza password (serve a tunslip6
# per il border router)
RUN groupadd -g ${GID} user \
    && useradd -m -u ${UID} -g ${GID} -s /bin/bash user \
    && echo 'user ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/user \
    && chmod 0440 /etc/sudoers.d/user

# Scorciatoia: "cooja" avvia il simulatore del fork
RUN printf '#!/bin/sh\ncd /home/user/contiki-ng/tools/cooja && exec ant run\n' > /usr/local/bin/cooja \
    && chmod +x /usr/local/bin/cooja

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

WORKDIR /home/user/contiki-ng
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["bash"]
