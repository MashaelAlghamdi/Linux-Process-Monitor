#!/usr/bin/env bash
# measure_refresh_time.sh (Task 1)
#
# Measures how long one refresh takes as the number of processes grows.
# For N = 0, 100, 500, 1000 extra processes ("sleep 300", the many processes load):
# time "./procmon -b -n 1 > /dev/null" REPEAT times and average.
# With -n 1 procmon does one refresh and exits, so the time is one full
# collect + parse + compute + format cycle plus program start and exit.

cd "$(dirname "$0")/.." || exit 2
[ -x ./procmon ] || make procmon >/dev/null || exit 2
REPEAT=${1:-5}
mkdir -p docs/results
OUT=docs/results/refresh_time.csv
echo "extra_processes,total_processes,avg_ms,min_ms,max_ms" > "$OUT"

if [ -x scripts/many_procs ]; then LOAD="scripts/many_procs"; else LOAD="sleep 300 stand in"; fi
echo "load command: $LOAD"
printf "%-8s %-8s %-8s %-8s %-8s\n" "EXTRA" "TOTAL" "AVG_MS" "MIN_MS" "MAX_MS"

pids=()
started=0
for N in 0 100 500 1000; do
    while [ "$started" -lt "$N" ]; do
        sleep 300 & pids+=($!); started=$((started + 1))
    done
    sleep 1
    total=$(ls /proc | grep -c '^[0-9]')
    times=()
    for k in $(seq "$REPEAT"); do
        a=$(date +%s%N); ./procmon -b -n 1 > /dev/null; b=$(date +%s%N)
        times+=($(( (b - a) / 1000 )))   # microseconds
    done
    stats=$(printf "%s\n" "${times[@]}" | awk '{s+=$1; if(NR==1||$1<mn)mn=$1; if($1>mx)mx=$1}
        END{printf "%.2f %.2f %.2f", s/NR/1000, mn/1000, mx/1000}')
    read -r avg mn mx <<< "$stats"
    printf "%-8s %-8s %-8s %-8s %-8s\n" "$N" "$total" "$avg" "$mn" "$mx"
    echo "$N,$total,$avg,$mn,$mx" >> "$OUT"
done
kill "${pids[@]}" 2>/dev/null; wait 2>/dev/null
echo "saved $OUT"
