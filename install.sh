#!/bin/sh
# Install hg680p-status-leds on an Armbian Fiberhome HG680P (Amlogic S905X).
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo ./install.sh" >&2
    exit 1
fi

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

install -m 0755 "$DIR/hg680p-indikator" /usr/local/bin/hg680p-indikator
install -m 0644 "$DIR/hg680p-indikator.service" /etc/systemd/system/hg680p-indikator.service
systemctl daemon-reload
systemctl enable --now hg680p-indikator.service

echo "Installed. Power LED = server health, LAN LED = CPU activity."
echo "Check status: systemctl status hg680p-indikator"
