#!/usr/bin/env bash
# Usage: budget.sh [--job-mb N] [--reserve-mb N]
# Prints what the machine can take right now: cores, load, available memory, swap activity,
# RAM-backed /tmp use, and the largest processes by owner. With --job-mb (peak MB of one heavy
# job, such as a build or test run), prints how many such jobs fit at once after keeping
# --reserve-mb (default 2000) free. Linux and macOS. Exit 0 always; it only reports.
set -euo pipefail

job=0
reserve=2000
while [ "$#" -gt 0 ]; do
  case "$1" in
    --job-mb) job="${2:?--job-mb needs a number}"; shift 2 ;;
    --reserve-mb) reserve="${2:?--reserve-mb needs a number}"; shift 2 ;;
    *) echo "usage: budget.sh [--job-mb N] [--reserve-mb N]" >&2; exit 2 ;;
  esac
done

if [ -r /proc/meminfo ]; then
  cores="$(nproc)"
  avail="$(awk '/^MemAvailable:/ {print int($2/1024)}' /proc/meminfo)"
  total="$(awk '/^MemTotal:/ {print int($2/1024)}' /proc/meminfo)"
  swap_used="$(awk '/^SwapTotal:/ {t=$2} /^SwapFree:/ {f=$2} END {print int((t-f)/1024)}' /proc/meminfo)"
  s1="$(awk '/^pswpin/ {print $2}' /proc/vmstat)"; sleep 1; s2="$(awk '/^pswpin/ {print $2}' /proc/vmstat)"
  swapin="$((s2 - s1)) pages/s"
  load="$(cut -d' ' -f1 /proc/loadavg)"
else
  cores="$(sysctl -n hw.ncpu)"
  page="$(sysctl -n hw.pagesize)"
  total="$(( $(sysctl -n hw.memsize) / 1048576 ))"
  avail="$(vm_stat | awk -v p="$page" '/Pages free|Pages inactive|Pages speculative/ {gsub(/\./,"",$NF); s+=$NF} END {print int(s*p/1048576)}')"
  swap_used="$(sysctl -n vm.swapusage | awk '{print int($6)}')"
  swapin="n/a"
  load="$(sysctl -n vm.loadavg | awk '{print $2}')"
fi

echo "cores $cores  load $load"
echo "memory available ${avail} MB of ${total} MB  swap used ${swap_used} MB  swap-in $swapin"
if df -P /tmp 2>/dev/null | awk 'NR==2 {exit !($1=="tmpfs")}'; then
  echo "/tmp is RAM-backed (tmpfs), using $(df -Pm /tmp | awk 'NR==2 {print $3}') MB: scratch written there costs memory"
fi
echo "largest processes (MB, owner, command):"
{ ps -eo rss=,user=,comm= 2>/dev/null | sort -rn | head -6 | awk '{printf "  %6d %-10s %s\n", $1/1024, $2, $3}'; } || true

if [ "$job" -gt 0 ]; then
  slots=$(( (avail - reserve) / job ))
  [ "$slots" -lt 0 ] && slots=0
  cpu_slots=$(( cores / 2 )); [ "$cpu_slots" -lt 1 ] && cpu_slots=1
  [ "$slots" -gt "$cpu_slots" ] && slots="$cpu_slots"
  echo "heavy jobs of ${job} MB that fit now: $slots (keeps ${reserve} MB free, at most half the cores)"
fi
