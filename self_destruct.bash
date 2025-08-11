#!/usr/bin/env bash
# self_destruct.bash
# Deletes a file after a specific time has passed.
# - Set `file` to the full path of the file to remove.
# - Set `self_destruct_time` to the deletion time (supports epoch seconds,
#   or common human-readable formats; tries GNU date and BSD/macOS date).
# - Intended to be run every minute via cron.

set -euo pipefail

# ====== CONFIGURE THESE TWO VARIABLES ======
file="/full/path/to/your/file.ext"
# Examples:
# self_destruct_time="2025-08-15 23:40:00 -0600"
# self_destruct_time="2025-08-15 23:40:00"  # local time
# self_destruct_time="1692230400"           # epoch seconds
self_destruct_time="2025-08-15 23:40:00 -0600"
# ==========================================

log() {
  printf '[%s] %s\n' "$(date '+%Y-%m-%d %H:%M:%S %z')" "$*" || true
}

command_exists() { command -v "$1" >/dev/null 2>&1; }

parse_to_epoch() {
  local input="$1" out=""
  if [[ "$input" =~ ^[0-9]+$ ]]; then
    echo "$input"
    return 0
  fi
  if command_exists date; then
    out="$(date -d "$input" +%s 2>/dev/null || true)"
    if [[ -n "$out" ]]; then
      echo "$out"
      return 0
    fi
  fi
  if command_exists date; then
    out="$(date -j -f "%Y-%m-%d %H:%M:%S %z" "$input" +%s 2>/dev/null || true)"
    if [[ -n "$out" ]]; then
      echo "$out"
      return 0
    fi
    out="$(date -j -f "%Y-%m-%d %H:%M:%S" "$input" +%s 2>/dev/null || true)"
    if [[ -n "$out" ]]; then
      echo "$out"
      return 0
    fi
    out="$(date -j -f "%Y-%m-%dT%H:%M:%S%z" "$input" +%s 2>/dev/null || true)"
    if [[ -n "$out" ]]; then
      echo "$out"
      return 0
    fi
  fi
  return 1
}

if [[ -z "${file:-}" || -z "${self_destruct_time:-}" ]]; then
  log "ERROR: 'file' and 'self_destruct_time' must be set."
  exit 2
fi

if [[ ! -e "$file" ]]; then
  exit 0
fi

if [[ ! -f "$file" && ! -L "$file" ]]; then
  log "Skipping: '$file' is not a regular file."
  exit 0
fi

if ! target_epoch="$(parse_to_epoch "$self_destruct_time")"; then
  log "ERROR: Could not parse self_destruct_time ('$self_destruct_time')."
  exit 2
fi

now_epoch="$(date +%s)"

if (( now_epoch >= target_epoch )); then
  if command_exists shred; then
    shred -u -z -n 3 -- "$file" && log "Shredded and deleted '$file'." && exit 0
    log "WARN: shred failed; attempting rm."
  fi
  rm -f -- "$file" && log "Deleted '$file'." && exit 0
  log "ERROR: Failed to delete '$file'."
  exit 1
fi

exit 0
