# uConsole CM4 Charging Boost (udev rule)

Persistent udev rule to increase uConsole CM4 charging current via the AXP PMIC. Sets max constant charge current to 2,200,000 µA (2.2 A) and constant charge current to 2,000,000 µA (2.0 A).

## Features
- Creates /etc/udev/rules.d/99-uconsole-charging.rules
- Targets axp20x-battery PMIC sysfs interface
- Applies on boot; optional immediate apply
- Simple verify and revert steps

## Requirements
- uConsole CM4 (AXP PMIC exposed as axp20x-battery)
- Raspberry Pi OS (or Debian-based) with udev
- sudo privileges

## Quick Start
```bash
chmod +x apply_uconsole_charging.sh
sudo ./apply_uconsole_charging.sh
sudo reboot
```

## Verify
```bash
cat /sys/class/power_supply/axp20x-battery/constant_charge_current
cat /sys/class/power_supply/axp20x-battery/constant_charge_current_max
```
Expected:
- constant_charge_current: 2000000
- constant_charge_current_max: 2200000

## Revert
```bash
sudo rm -f /etc/udev/rules.d/99-uconsole-charging.rules
sudo udevadm control --reload
sudo udevadm trigger
sudo reboot
```

## Notes
- Works on many CM4 units; may not apply on some revisions (e.g., A06) or if PMIC/Kernel blocks the change.
- Max often cited is 2,500,000 µA. Higher values may stress battery/PMIC.

## Disclaimer
Use at your own risk. Increasing charge current can increase heat and impact battery health. Verify hardware compatibility, keep backups, and monitor temperatures.