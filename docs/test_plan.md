# procmon Test Plan

Each test is listed before it is run. **Type**: *normal* = everyday use, *edge* = unusual but allowed, *error* = wrong input or a failure. Results are recorded in `docs/test_results.md`.

Load scripts are in `scripts/`. Run them in a second terminal, and stop them afterwards with `pkill yes; pkill sleep; pkill -f 500_000_000; pkill shortproc`.

| ID | Test | Type | Steps | Expected result | Run by |
|---|---|---|---|---|---|
| T1 | Normal load on system | normal | Run `./procmon` | Summary line and process list appear. CPU shows N/A on the first screen, then numbers from the second refresh (2 s later). | Task 4 |
| T2 | Keys | normal | In `./procmon`, press `p`, `c`, `m`, `r`; then `n` (name), `u` (user) and `s` (state), each with a value + Enter; then `x`; then the arrow keys, PgUp, PgDn, Home and End; then `q` | List re-sorts by PID, CPU, memory and reverses; each filter shows only matching programs; `x` clears the filters; the list scrolls; `q` exits cleanly. | Task 4 |
| T3 | Plain mode | normal | `./procmon -b -n 3`, then `echo $?` | Prints 3 refreshes as plain text, then "exited cleanly after 3 refreshes". Exit code 0. | Task 4 |
| T4 | CPU-heavy program | normal | `scripts/cpu_load &`, then `./procmon` (sorted by CPU) | The `yes` program moves to the top. Its CPU % is about 100 ÷ number of cores (`nproc`). | Task 4 |
| T5 | Memory-heavy program | normal | `scripts/mem_load &`, then `./procmon`, press `m` | The `python3` program moves to the top when sorted by memory, using about 500 MB. | Task 4 |
| T6 | Many programs | normal | `time ./procmon -b -n 10 > /dev/null`, then `scripts/many_procs 1000`, then the same `time` command again, compare the two outputs | About 1000 extra `sleep` programs are listed. No crash. The second time is only a little longer than the first, so refreshes stay on time. | Task 4 |
| T7 | Zombie | edge | `scripts/zombie`, then `./procmon` | A program with state Z is listed, with memory N/A. No crash. | Task 4 |
| T8 | Strange name | edge | `scripts/odd_name`, then `./procmon`, filter by name `odd` | `my (odd) proc` is shown with its full name, spaces and brackets included. | Task 4 |
| T9 | Very short programs | edge | `scripts/measure_missed` (it runs procmon at every 0.1 s, 0.5 s and 2 s, starts 100 short programs each time, and prints how many procmon saw) | No crash. Three lines like every 0.1 seconds: `saw X of 100`. Fewer are seen as the delay grows.| Task 4 |
| T10 | Programs ending while being read | edge | Run `scripts/stability_test.sh` (it runs procmon for 1200 refreshes, every 0.5 s, about 10 minutes, while starting short programs over and over) | procmon never crashes or freezes. | Task 3 |
| T11 | Ctrl+C in full screen | edge | In `./procmon`, press Ctrl+C | The normal terminal comes back and procmon exits cleanly. | Task 4 |
| T12 | `kill` (SIGTERM) | edge | `./procmon -b > out.txt &`, wait a few seconds, `kill %1`, then `tail -1 out.txt` | procmon stops cleanly; the last line is "exited cleanly after N refreshes". | Task 4 |
| T13 | Small window | edge | Make the terminal window very small, then `./procmon` | The screen still draws (fewer rows) without crashing. | Task 4 |
| T14 | List full | edge | Run `scripts/many_procs 3000` | Third line ends with "Showing X of about N (list full)", such that X is the limit set in main.c. | Task 4 |
| T15 | Permission denied | edge | Run `scripts/permission_test.sh` | Other users' programs that cannot be read are skipped; procmon keeps running. | Task 1 |
| T16 | Bad `-d` value | error | `./procmon -d abc`, `./procmon -d 2x`, `./procmon -d 0`, each followed by `echo $?` | Error "-d needs seconds between 0.1 and 60". Exit code 2. | Task 4 |
| T17 | Bad `-n` value | error | `./procmon -n abc`, `./procmon -n 3abc`, `./procmon -n 0`, `./procmon -n 3.0` each followed by `echo $?` | Error "-n needs a positive number". Exit code 2. | Task 4 |
| T18 | Unknown option | error | `./procmon -z`, then `echo $?` | Usage message is printed. Exit code 2. | Task 4 |
| T19 | Failure while running | error | At the start of `refresh_tick` (after `App *a = ctx;`), add `static int k = 0;` and `if (++k == 3) { a->failed = 1; a->err_type = ERR_IO; a->err_ctx = "test"; return 1; }`, then `make`, `./procmon`, `echo $?` (remove the two lines and `make` again afterwards) | After about 4 s procmon closes; `procmon: test: input/output error` stays visible on the normal screen. Exit code 1. | Task 4 |
| T20 | Automated tests | normal | `make test` | All 4 test programs pass: `test_collector` ("Task 1 tests passed"), `test_metrics` ("All 10 tests passed"), `test_system` ("17 passed, 0 failed") and `test_ui` ("Task 3 tests passed"). | Task 4 |
| T21 | Accuracy vs top and ps | normal | Compare the readings of top, ps, and procmon | procmon's numbers are close to top's and ps's. Table of process, procmon, top, ps, difference. | Task 2 |
| T22 | procmon's own overhead | normal | `scripts/measure_overhead.sh` (procmon's own CPU % and memory at refreshes every 0.5, 2 and 5 s) | procmon itself uses little CPU and memory, and less when it refreshes less often. Table of the three intervals. | Task 1 |
| T23 | Refresh time vs number of programs | normal | `scripts/measure_refresh_time.sh`, then `python3 scripts/plot_refresh_time.py` | Refresh time grows as more programs run, but stays well below the refresh interval. Table and graph. | Task 1 |
|