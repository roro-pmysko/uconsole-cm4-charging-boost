#!/bin/bash
# Purpose: Persistently increase uConsole CM4 charge current via a udev rule.
# Requires: sudo, udev, axp20x-battery sysfs path.

set -euo pipefail

RULE_PATH="/etc/udev/rules.d/99-uconsole-charging.rules"
PMIC_PATH="/sys/class/power_supply/axp20x-battery"
MAX_UA="2200000"  # 2.2 A
CUR_UA="2000000"  # 2.0 A

need_root() {
  if [ "$(id -u)" -ne 0 ]; then
    echo "Please run with sudo: sudo ./apply_uconsole_charging.sh" >&2
    exit 1
  fi
}

check_env() {
  if [ ! -d "$PMIC_PATH" ]; then
    echo "PMIC path not found: $PMIC_PATH" >&2
    echo "Your hardware/kernel may use a different name or not support this method." >&2
    exit 1
  fi
  command -v udevadm >/dev/null 2>&1 || {
    echo "udevadm not found. Install udev and try again." >&2
    exit 1
  }
}

write_rule() {
  echo "Writing udev rule to $RULE_PATH ..."
  echo "KERNEL==\"axp20x-battery\", ATTR{constant_charge_current_max}=\"$MAX_UA\", ATTR{constant_charge_current}=\"$CUR_UA\"" \
    | tee "$RULE_PATH" >/dev/null
  chmod 0644 "$RULE_PATH"
}

reload_udev() {
  echo "Reloading udev and triggering ..."
  udevadm control --reload
  udevadm trigger
}

apply_now_optional() {
  # Best-effort immediate apply (some kernels allow direct sysfs write)
  if [ -w "$PMIC_PATH/constant_charge_current" ] && [ -w "$PMIC_PATH/constant_charge_current_max" ]; then
    echo "Applying values immediately (best-effort) ..."
    echo "$MAX_UA" > "$PMIC_PATH/constant_charge_current_max" || true
    echo "$CUR_UA" > "$PMIC_PATH/constant_charge_current" || true
  fi
}

show_values() {
  echo "Current values:"
  if [ -r "$PMIC_PATH/constant_charge_current" ]; then
    echo -n "constant_charge_current: "
    cat "$PMIC_PATH/constant_charge_current"
  fi
  if [ -r "$PMIC_PATH/constant_charge_current_max" ]; then
    echo -n "constant_charge_current_max: "
    cat "$PMIC_PATH/constant_charge_current_max"
  fi
}

main() {
  need_root
  check_env
  write_rule
  reload_udev
  apply_now_optional
  show_values
  echo "Done. Reboot recommended to ensure persistence."
}

main "$@"