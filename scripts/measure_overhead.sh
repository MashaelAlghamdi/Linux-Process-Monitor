#!/usr/bin/env bash
# measure_overhead.sh (Task 1)
#
# Measures procmon's own CPU and memory cost at refresh intervals 0.5, 2 and 5 s.
# For each interval: start "./procmon -d I -b" in the background, wait WARMUP
# seconds, then take 5 readings of "ps -o %cpu,rss" 2 s apart and average them.

cd "$(dirname "$0")/.." || exit 2
[ -x ./procmon ] || make procmon >/dev/null || exit 2
WARMUP=${1:-20}
mkdir -p docs/results
OUT=docs/results/overhead.csv
echo "interval_s,ps_cpu_percent,rss_kb,window_cpu_percent" > "$OUT"

printf "%-10s %-10s %-10s %-10s\n" "INTERVAL" "PS_CPU%" "RSS_KB" "WIN_CPU%"
for I in 0.5 2 5; do
    ./procmon -d "$I" -b > /dev/null 2>&1 &
    PID=$!
    sleep "$WARMUP"
    t0=$(awk '{print $1}' /proc/$PID/schedstat); s0=$(date +%s.%N)
    cpu_sum=0; rss_sum=0
    for k in 1 2 3 4 5; do
        read -r c r < <(ps -o %cpu=,rss= -p "$PID")
        cpu_sum=$(awk -v a="$cpu_sum" -v b="$c" 'BEGIN{print a+b}')
        rss_sum=$((rss_sum + r))
        sleep 2
    done
    t1=$(awk '{print $1}' /proc/$PID/schedstat); s1=$(date +%s.%N)
    kill "$PID"; wait "$PID" 2>/dev/null
    cpu=$(awk -v s="$cpu_sum" 'BEGIN{printf "%.2f", s/5}')
    rss=$((rss_sum / 5))
    win=$(awk -v a="$t0" -v b="$t1" -v x="$s0" -v y="$s1" \
          'BEGIN{printf "%.3f", (b-a)/1e9/(y-x)*100}')
    printf "%-10s %-10s %-10s %-10s\n" "$I" "$cpu" "$rss" "$win"
    echo "$I,$cpu,$rss,$win" >> "$OUT"
done
echo "saved $OUT (CPU cores: $(nproc))"
