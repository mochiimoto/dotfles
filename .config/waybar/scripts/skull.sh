#!/usr/bin/env bash
# Mochii // dotfles // skull animation for Waybar (needs the Skulltype font).
set -euo pipefail

CPU_USAGE=0.0
SLEEP_AFTER=4

AWAKE_FRAMES=({A..S})
SLEEP_FRAMES=({a..t})

COUNT=0

read_cpu() {
  awk '/^cpu /{
    user=$2; nice=$3; sys=$4; idle=$5;
    active = user + nice + sys;
    total = active + idle;
    printf "%d %d\n", active, total;
    exit
  }' /proc/stat
}

read -r prev_active prev_total < <(read_cpu)

while true; do
  read -r active total < <(read_cpu)

  delta_active=$((active - prev_active))
  delta_total=$((total - prev_total))

  if [ "$delta_total" -le 0 ] || [ "$delta_active" -lt 0 ]; then
    utilization="0.0000"
  else
    utilization=$(awk -v a="$delta_active" -v t="$delta_total" 'BEGIN { printf "%.4f", (a / t) }')
  fi

  CPU_USAGE=$utilization

  SPEED=$(awk -v u="$CPU_USAGE" 'BEGIN { printf "%.2f", 1 / (4 + (u * 100)) }')
  # clip minimum speed
  if (($(echo "$SPEED < 0.05" | bc -l))); then
    SPEED=0.05
  fi

  # Fall asleep after SLEEP_AFTER consecutive low-CPU ticks.
  if (($(echo "$CPU_USAGE < 0.02" | bc -l))); then
    COUNT=$((COUNT + 1))
  else
    COUNT=0
  fi

  if [ "$COUNT" -ge "$SLEEP_AFTER" ]; then
    # Sleeping
    for s in "${SLEEP_FRAMES[@]}"; do
      echo "$s"
      sleep "$SPEED"
    done
  elif (($(echo "$CPU_USAGE > 0.6" | bc -l))); then
    # Busy: first 9 frames
    for i in "${AWAKE_FRAMES[@]:0:9}"; do
      echo "$i"
      sleep "$SPEED"
    done
  else
    # Awake: frames J..S
    for i in "${AWAKE_FRAMES[@]:9}"; do
      echo "$i"
      sleep "$SPEED"
    done
  fi

  prev_active=$active
  prev_total=$total
done
