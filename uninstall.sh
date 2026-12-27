#!/bin/sh
# Remove hg680p-status-leds.
set -eu

if [ "$(id -u)" -ne 0 ]; then
    echo "Run as root: sudo ./uninstall.sh" >&2
    exit 1
fi

systemctl disable --now hg680p-indikator.service 2>/dev/null || true
rm -f /etc/systemd/system/hg680p-indikator.service /usr/local/bin/hg680p-indikator
systemctl daemon-reload

echo "Removed."
