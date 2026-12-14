FROM jlesage/baseimage-gui:debian-12-v4.15.3

# Debian 12 ships libxcb-util.so.1 in libxcb-util1. The old symlink from
# libxcb-util.so.0.0.0 was a Debian 10 workaround and the source file is gone.
# libgl1, libegl1, and libxkbcommon0 are the runtime libraries the PyQt5 wheel needs.
RUN add-pkg \
        firefox-esr \
        python3 \
        python3-pip \
        libxcb-util1 \
        libxcb-icccm4 \
        libxcb-image0 \
        libxcb-keysyms1 \
        libxcb-render-util0 \
        libxcb-shape0 \
        libxcb-xinerama0 \
        libxcb-xkb1 \
        libxkbcommon0 \
        libxkbcommon-x11-0 \
        libgl1 \
        libegl1 \
        libfontconfig1 \
        libdbus-1-3 \
        libglib2.0-0

# Debian 12 marks the system Python as externally managed (PEP 668).
# requirements.txt is the manifest Dependabot uses for tdmgr updates.
COPY requirements.txt /tmp/requirements.txt
ENV PIP_BREAK_SYSTEM_PACKAGES=1
RUN python3 -m pip install --no-cache-dir --upgrade pip \
 && python3 -m pip install --no-cache-dir -r /tmp/requirements.txt \
 && plugin="$(find /usr/local/lib -name libqxcb.so)" \
 && ldd "$plugin" > /tmp/qxcb.ldd \
 && ! grep -q 'not found' /tmp/qxcb.ldd

COPY startapp.sh /startapp.sh
RUN chmod 755 /startapp.sh \
 && set-cont-env APP_NAME "Tasmota Device Manager"

ENV TZ="UTC"

VOLUME /config
