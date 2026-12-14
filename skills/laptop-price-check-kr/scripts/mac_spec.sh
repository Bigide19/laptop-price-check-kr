#!/usr/bin/env bash
# Read-only spec and condition report for the Mac this runs on.
# Prints no serial number, UUID or provisioning UDID: the output is meant to be pasted into chats.
set -u

if [ "$(uname -s)" != "Darwin" ]; then
  echo "mac_spec.sh runs on macOS only. On Windows use scripts/win_spec.ps1." >&2
  exit 1
fi

hw=$(system_profiler SPHardwareDataType 2>/dev/null)
field() { printf '%s\n' "$1" | awk -F': ' -v k="$2" '$1 ~ "^ *"k"$" {print $2; exit}'; }
# A blank value means the read was blocked (e.g. by a sandbox), not that the feature is off.
kv() { printf '%s: %s\n' "$1" "${2:-(unavailable)}"; }

echo "## Model"
kv model_name "$(field "$hw" 'Model Name')"
kv model_identifier "$(field "$hw" 'Model Identifier')"
# Part number such as MXXX3KH/A: the KH/A suffix means a Korean-market unit.
kv model_number "$(field "$hw" 'Model Number')"
kv chip "$(field "$hw" 'Chip')"
kv cpu_cores "$(field "$hw" 'Total Number of Cores')"
kv gpu_cores "$(system_profiler SPDisplaysDataType 2>/dev/null | awk -F': ' '/Total Number of Cores/ {print $2; exit}')"
kv memory "$(field "$hw" 'Memory')"
kv macos "$(sw_vers -productVersion)"

echo
echo "## Display"
system_profiler SPDisplaysDataType 2>/dev/null | awk '
  /Display Type: Built-in/ {b=1}
  b && /Resolution:/ {sub(/^ */,""); print "builtin_" $0; exit}'

echo
echo "## Storage"
# Capacity precedes the mount line within a volume block; drive fields follow it, so read them only after "/".
system_profiler SPStorageDataType 2>/dev/null | awk -F': ' '
  /Capacity:/ && !root {c=$2}
  /Mount Point: \/$/ {root=1}
  root && /Device Name:/ && !d {d=$2}
  root && /S.M.A.R.T. Status:/ {print "internal_capacity: " c; print "ssd_model: " d; print "smart_status: " $2; exit}'

echo
echo "## Battery"
pw=$(system_profiler SPPowerDataType 2>/dev/null)
kv cycle_count "$(field "$pw" 'Cycle Count')"
kv condition "$(field "$pw" 'Condition')"
kv maximum_capacity_reported "$(field "$pw" 'Maximum Capacity')"
# The OS-reported percentage is rounded and smoothed; raw mAh against design capacity is the harder number.
raw=$(ioreg -rn AppleSmartBattery 2>/dev/null)
# Newer macOS keeps these only inside the BatteryData dict ("Key"=123), older ones at top level ("Key" = 123).
rawkey() { printf '%s\n' "$raw" | grep -oE "\"$1\" ?= ?[0-9]+" | head -1 | grep -oE '[0-9]+$'; }
rawmax=$(rawkey AppleRawMaxCapacity)
design=$(rawkey DesignCapacity)
if [ -n "$rawmax" ] && [ -n "$design" ] && [ "$design" -gt 0 ] 2>/dev/null; then
  echo "raw_max_mAh: $rawmax"
  echo "design_mAh: $design"
  echo "raw_health_pct: $(awk -v a="$rawmax" -v b="$design" 'BEGIN{printf "%.1f", a*100/b}')"
fi
kv charger_plugged_in_now_watts "$(printf '%s\n' "$pw" | awk -F': ' '/Wattage \(W\)/ {print $2; exit}')"

echo
echo "## Management and locks (matters when buying an ex-company Mac)"
# Keep only the two yes/no lines: an enrolled Mac also prints the MDM server URL, which names the employer.
profiles status -type enrollment 2>/dev/null | grep -E '^(Enrolled via DEP|MDM enrollment):' | sed 's/^/mdm: /'
kv activation_lock "$(field "$hw" 'Activation Lock Status')"
kv filevault "$(fdesetup status 2>/dev/null | head -1)"
