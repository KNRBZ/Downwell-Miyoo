#!/bin/sh
set -u
MYDIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
LOG="$MYDIR/downwell.log"
SAVE="$MYDIR/saves"
CPU="/mnt/SDCARD/.tmp_update/bin/cpuclock"

mkdir -p "$SAVE"
: > "$LOG"
log() { echo "[downwell-v21] $*" >> "$LOG"; }

chmod +x "$MYDIR/butterscotch" 2>/dev/null || true

export HOME="$SAVE"
export XDG_CONFIG_HOME="$SAVE"
export SDL_NOMOUSE=1
export SDL_HIDE_BATTERY=1

MODEL=$(cat /tmp/deviceModel 2>/dev/null || true)

case "$MODEL" in
    354)
        OUT_W=640
        OUT_H=480
        [ -x "$CPU" ] && "$CPU" 1800 >> "$LOG" 2>&1 || true
        ;;
    283)
        OUT_W=752
        OUT_H=560
        [ -x "$CPU" ] && "$CPU" 1600 >> "$LOG" 2>&1 || true
        ;;
    *)
        OUT_W=640
        OUT_H=480
        ;;
esac

export DOWNWELL_WINDOW_W="$OUT_W"
export DOWNWELL_WINDOW_H="$OUT_H"

cd "$MYDIR" || exit 22

log "native Miyoo host ${OUT_W}x${OUT_H}; V20 runtime fixes + corrected builder verification; original data.win"

"$MYDIR/butterscotch" \
    --renderer software \
    --window-size "${OUT_W}x${OUT_H}" \
    "$MYDIR/data.win" >> "$LOG" 2>&1

RC=$?
log "Exit code: $RC"
exit "$RC"
