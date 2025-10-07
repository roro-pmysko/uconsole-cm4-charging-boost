# User Guide: uConsole CM4 Charging Boost

> Warning  
> Raising charge current can increase heat and affect battery longevity. Proceed carefully and monitor the device.

## What this does
- Installs a persistent udev rule:
  - constant_charge_current_max = 2200000 (2.2 A)
  - constant_charge_current      = 2000000 (2.0 A)
- Target: /sys/class/power_supply/axp20x-battery

## Steps

### 1) Copy the script to your uConsole
- File: `apply_uconsole_charging.sh` (from this repo)

### 2) Make it executable
```bash
chmod +x apply_uconsole_charging.sh
```

### 3) Apply the rule (sudo)
```bash
sudo ./apply_uconsole_charging.sh
sudo reboot
```

### 4) Verify after reboot
```bash
cat /sys/class/power_supply/axp20x-battery/constant_charge_current
cat /sys/class/power_supply/axp20x-battery/constant_charge_current_max
```
Expected:
- 2000000
- 2200000

## Troubleshooting
- Rule not applied:
  ```bash
  ls -l /etc/udev/rules.d/99-uconsole-charging.rules
  sudo udevadm control --reload
  sudo udevadm trigger
  sudo udevadm test /sys/class/power_supply/axp20x-battery 2>&1 | grep -i uconsole
  dmesg | tail -n 100
  ```
- Different PMIC path:
  ```bash
  ls /sys/class/power_supply/
  ```
  If `axp20x-battery` is missing, your hardware/kernel may use a different PMIC or name.

- Conservative values
  If unstable or warm, lower current (e.g., 1500000/1800000). Edit the rule file accordingly.

## Revert
```bash
sudo rm -f /etc/udev/rules.d/99-uconsole-charging.rules
sudo udevadm control --reload
sudo udevadm trigger
sudo reboot
```

## Conclusion
This method persistently raises charge current to improve charging speed on many uConsole CM4 units, with clear verify and revert steps.

## Disclaimer
Provided “as is”, without warranty. You are responsible for device safety and data. Monitor charging temps and behavior.