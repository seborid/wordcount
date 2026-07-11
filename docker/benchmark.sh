#!/usr/bin/env bash
set -u

cd "$(dirname "$0")"

if [ "$#" -gt 0 ]; then
    PROCS=("$@")
else
    PROCS=(2 4 6 8)
fi

CSV="../code/benchmark_times.csv"
LOG_DIR="../code/benchmark_logs"
mkdir -p "$LOG_DIR"

echo "processes,big_file_ms,small_files_ms,exit_code" > "$CSV"
printf "%10s | %14s | %15s | %9s\n" "processes" "big_file_ms" "small_files_ms" "exit"
printf "%10s-+-%14s-+-%15s-+-%9s\n" "----------" "--------------" "---------------" "---------"

for np in "${PROCS[@]}"; do
    log="$LOG_DIR/np${np}.log"
    echo "Running with MPI_PROCESSES=$np ..." >&2

    set +e
    MPI_PROCESSES="$np" docker compose up --no-build --abort-on-container-exit --exit-code-from node1 > "$log" 2>&1
    rc=$?
    set -e

    mapfile -t times < <(sed -n 's/.*word count: \([0-9.][0-9.]*\) ms.*/\1/p' "$log")
    big="${times[0]:-NA}"
    small="${times[1]:-NA}"

    echo "$np,$big,$small,$rc" >> "$CSV"
    printf "%10s | %14s | %15s | %9s\n" "$np" "$big" "$small" "$rc"

    if [ "$rc" -ne 0 ]; then
        echo "Run failed for np=$np. See $log" >&2
    fi
done

echo
echo "CSV saved to: /home/seborid/wordcount/code/benchmark_times.csv"
echo "Logs saved to: /home/seborid/wordcount/code/benchmark_logs/"
