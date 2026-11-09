FROM ubuntu:24.04

# see https://signal.org/download/linux/
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get -y install --no-install-recommends \
    ca-certificates gpg wget \
    dbus dbus-x11 \
    libasound2t64 libpulse0 libcanberra-gtk3-module \
    libgl1 libglx-mesa0 libgl1-mesa-dri \
    libnotify4 libsecret-1-0 \
    fonts-noto-color-emoji fonts-dejavu-core \
    && rm -rf /var/lib/apt/lists/*

RUN wget -qO- https://updates.signal.org/desktop/apt/keys.asc | gpg --dearmor > /usr/share/keyrings/signal-desktop-keyring.gpg && \
    wget -qO /etc/apt/sources.list.d/signal-desktop.sources https://updates.signal.org/static/desktop/apt/signal-desktop.sources && \
    apt-get update && apt-get -y install signal-desktop && rm -rf /var/lib/apt/lists/*

# Unprivileged user; run.sh uses --userns=keep-id so uid matches the host user
# and the bind-mounted data dir is writable. Ubuntu 24.04 ships "ubuntu" as uid 1000.
USER ubuntu
ENV HOME=/home/ubuntu
WORKDIR /home/ubuntu

# --no-sandbox: chromium sandbox can't nest inside an unprivileged container
# --password-store=basic: no keyring in container; without this Signal can't
#   store its DB key and you'd have to re-link every time.
ENTRYPOINT ["dbus-run-session","--","signal-desktop","--no-sandbox","--password-store=basic","--ozone-platform-hint=auto"]
