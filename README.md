# hg680p-status-leds

Enterprise-style status LEDs for the Fiberhome HG680P set-top box running
Armbian. The name says what it does: it turns the box's front-panel LEDs
into live status indicators, the way a real server's lights behave.

- **Power LED = server health.** Green when healthy, orange on warning,
  red when critical or when the Ethernet link is down. The pulse is slow
  and irregular when healthy and speeds up as things get worse.
- **LAN LED = CPU activity.** Green below 50% CPU, red at or above it.
  The blink gets denser as CPU load rises.
- The two LEDs blink on separate schedules and never in sync, so the
  front panel reads like proper server indicator lights at a glance.

No dependencies beyond Python 3 and systemd, both already present on
Armbian. The daemon reads `/proc` and `/sys` only; it uses negligible
CPU and memory.

## Requirements

- Fiberhome HG680P (Amlogic S905X) running Armbian or a similar
  Debian-based system with systemd.
- Root access. The LEDs are driven through `/sys/class/gpio`.

Other S905X boxes may work if their LED GPIO pins match, but only the
HG680P is tested.

## Install

One command:

```sh
curl -fsSL https://github.com/akbarisnanto/hg680p-status-leds/archive/refs/heads/main.tar.gz | tar xz && cd hg680p-status-leds-main && sudo ./install.sh
```

Or from a clone:

```sh
git clone https://github.com/akbarisnanto/hg680p-status-leds.git
cd hg680p-status-leds
sudo ./install.sh
```

The installer copies the daemon to `/usr/local/bin/hg680p-indikator`,
installs the `hg680p-indikator` systemd unit, and enables it at boot.
Check it with:

```sh
systemctl status hg680p-indikator
```

## How health is decided

Health is re-evaluated every 5 seconds from available RAM, swap use,
SoC temperature, and 1-minute load average:

| Signal              | Warning | Critical |
| ------------------- | ------- | -------- |
| RAM available       | < 18%   | < 8%     |
| Swap used           | > 95%   | > 99%    |
| Temperature         | >= 78°C | >= 88°C  |
| Load average (1 min)| >= 5    | >= 10    |

Any critical signal, or a lost Ethernet carrier, turns the power LED
red. Any warning signal turns it orange. Otherwise it stays green.

## Tuning the thresholds

Edit the constants at the top of `/usr/local/bin/hg680p-indikator`
(`WARN_*`, `CRIT_*`, and `LAN_RED_CPU`), then restart the service:

```sh
sudo systemctl restart hg680p-indikator
```

## Uninstall

```sh
sudo ./uninstall.sh
```

## Hardware notes and limitations

- GPIO pins: power LED 425/426, LAN LED 510/506. Each LED is
  dual-color: green `(1,0)`, red `(0,1)`, orange `(1,1)`, off `(0,0)`.
  The middle color is physically orange, because the LED combines red
  and green dies; there is no pure yellow.
- The middle front-panel LED (Wi-Fi) cannot be controlled from Linux.
  It is wired to the RTL8189FS Wi-Fi chip, and that chip's driver
  exposes no LED control, so it stays off under Armbian even while
  Wi-Fi is connected. This is a driver limitation, not something a
  script can fix.
- GPIO 505 is the USB reset line on this board and is deliberately
  not touched.

## License

MIT. See [LICENSE](LICENSE).
