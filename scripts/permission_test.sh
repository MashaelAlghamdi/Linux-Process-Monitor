#!/usr/bin/env bash
# permission_test.sh (Task 1)
#
# Checks that the collector skips processes it is not allowed to read.
# It remounts /proc with hidepid=1 for the whole system:
# other users' /proc/PID folders are still listed but cannot be opened.
# The script always puts /proc back (hidepid=0) when it ends.

cd "$(dirname "$0")/.." || exit 2
[ "$(id -u)" -eq 0 ] || { echo "run with sudo"; exit 2; }
TEST_USER=${1:-${SUDO_USER:-nobody}}
[ -x ./procmon ] || make procmon >/dev/null || exit 2
chmod o+rx . ./procmon 2>/dev/null

count_rows() { grep -cE '^ *[0-9]+ +[0-9]+ ' ; }
undo() { mount -o remount,hidepid=0 /proc; }
trap undo EXIT

echo "== before: /proc mount options"; mount | grep ' /proc '
ROOT_ROWS=$(./procmon -b -n 1 | count_rows)
USER_BEFORE=$(runuser -u "$TEST_USER" -- ./procmon -b -n 1 | count_rows)

mount -o remount,hidepid=1 /proc || { echo "remount failed"; exit 1; }
echo "== during: /proc mount options"; mount | grep ' /proc '
OTHER=$(ps -eo pid=,user= | awk -v u="$TEST_USER" '$2!=u{print $1; exit}')
echo "== $TEST_USER tries to read /proc/$OTHER/stat (owned by another user):"
runuser -u "$TEST_USER" -- cat /proc/$OTHER/stat 2>&1 | head -1
echo "== $TEST_USER lists /proc (folders are still visible):"
echo "numeric entries seen by $TEST_USER: $(runuser -u "$TEST_USER" -- ls /proc | grep -c '^[0-9]')"

OUT=$(runuser -u "$TEST_USER" -- ./procmon -b -n 1 2>&1); CODE=$?
USER_AFTER=$(printf "%s\n" "$OUT" | count_rows)
echo "== procmon as $TEST_USER with hidepid=1 (first 12 lines):"
printf "%s\n" "$OUT" | head -12
printf "%s\n" "$OUT" | tail -1

echo
echo "rows root sees (hidepid=0):           $ROOT_ROWS"
echo "rows $TEST_USER sees (hidepid=0):     $USER_BEFORE"
echo "rows $TEST_USER sees (hidepid=1):     $USER_AFTER"
echo "procmon exit code:                    $CODE"
if [ "$CODE" -eq 0 ] && [ "$USER_AFTER" -lt "$ROOT_ROWS" ]; then
    echo "RESULT: PASS (unreadable processes skipped, procmon kept running)"
else
    echo "RESULT: FAIL"
fi
undo; trap - EXIT
echo "== after: /proc mount options"; mount | grep ' /proc '
