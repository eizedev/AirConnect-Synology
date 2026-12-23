#!/bin/sh
# Start upstream's programs for real and check that they stay up and are the
# version the package claims. The other checks only read the files, so a
# program that is valid but dies right after its start would pass them.
#
# Runs only programs built for the machine it is started on. In CI that is
# x86_64. It needs no speaker: with none in the network the programs just
# keep searching. The options are the bare minimum, not the ones
# start-stop-status passes.
#
# Usage: tests/start_binaries.sh <upstream version> <binary> [<binary> ...]
#        A binary is named as upstream does: <program>-linux-<arch>
#        START_SECONDS=<n> sets how long each must stay up (default 10)
# Exit status: 0 if every program starts, stays up and reports the version.

set -eu

if [ $# -lt 2 ]; then
    echo "usage: $0 <upstream version> <binary> [<binary> ...]" >&2
    exit 2
fi

VERSION="$1"
shift
START_SECONDS="${START_SECONDS:-10}"
WORK=$(mktemp -d)
PID=""
FAIL=0

stop_program() {
    [ -n "$PID" ] || return 0
    kill -9 "$PID" 2>/dev/null || true
    wait "$PID" 2>/dev/null || true
    PID=""
}
trap 'stop_program; rm -rf "$WORK"' EXIT

for binary in "$@"; do
    name=$(basename "$binary")
    name=${name%%-*}
    log="$WORK/$name.log"

    # -Z: do not read commands from stdin. -x names a config that does not
    # exist, as on a first start, so the programs use their defaults.
    "$binary" -Z -x "$WORK/$name.xml" -d all=info >"$log" 2>&1 </dev/null &
    PID=$!
    sleep "$START_SECONDS"

    problem=""
    if ! kill -0 "$PID" 2>/dev/null; then
        status=0
        wait "$PID" || status=$?
        PID=""
        problem="ended within ${START_SECONDS} s (exit status ${status})"
    elif ! grep -F "Starting ${name} version: v${VERSION} " "$log" >/dev/null; then
        problem="does not report version ${VERSION}"
    fi
    stop_program

    if [ -z "$problem" ]; then
        echo "[OK] ${binary}: v${VERSION}, still running after ${START_SECONDS} s"
    else
        echo "[FAIL] ${binary}: ${problem}. Its output:"
        sed 's/^/    /' "$log"
        FAIL=1
    fi
done

exit "$FAIL"
