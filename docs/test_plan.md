# procmon Test Plan

Each test is listed before it is run. **Type**: *normal* = everyday use, *edge* = unusual but allowed, *error* = wrong input or a failure. Results are recorded in `docs/test_results.md`.

Load scripts are in `scripts/`. Run them in a second terminal, and stop them afterwards with `pkill yes; pkill sleep; pkill -f 500_000_000; pkill shortproc`.

| ID | Test | Type | Steps | Expected result | Run by |
|---|---|---|---|---|---|
| T1 | Normal load on system | normal | Run `./procmon` | Summary line and process list appear. CPU shows N/A on the first screen, then numbers from the second refresh (2 s later). | Task 4 |
| T2 | Keys | normal | In `./procmon`, press `p`, `c`, `m`, `r`, then `n` and type a name + Enter, then `x`, then `q` | List re-sorts by PID, CPU, memory and reverses; the name filter shows only matching programs; `x` clears it; `q` exits cleanly. | Task 4 |
| T3 | Plain mode | normal | `./procmon -b -n 3`, then `echo $?` | Prints 3 refreshes as plain text, then "exited cleanly after 3 refreshes". Exit code 0. | Task 4 |
| T4 | CPU-heavy program | normal | `scripts/cpu_load &`, then `./procmon` (sorted by CPU) | The `yes` program moves to the top. Its CPU % is about 100 ÷ number of cores (`nproc`). | Task 4 |
| T5 | Memory-heavy program | normal | `scripts/mem_load &`, then `./procmon`, press `m` | The `python3` program moves to the top when sorted by memory, using about 500 MB. | Task 4 |
| T6 | Many programs | normal | `scripts/many_procs 500`, then `./procmon` | About 500 extra `sleep` programs are listed. No crash, refresh stays on time. | Task 4 |
| T7 | Zombie | edge | `scripts/zombie`, then `./procmon` | A program with state Z is listed, with memory N/A. No crash. | Task 4 |
| T8 | Strange name | edge | `scripts/odd_name`, then `./procmon`, filter by name `odd` | `my (odd) proc` is shown with its full name, spaces and brackets included. | Task 4 |
| T9 | Very short programs | edge | `scripts/short_lived 100 &`, then `./procmon -b -d 0.1 -n 40 > out.txt` and count the `shortproc` PIDs | No crash. Some programs are missed; the number seen is recorded. Repeated at `-d 0.5` and `-d 2` for the graph. | Task 4 |
| T10 | Programs ending while being read | edge | Run `scripts/short_lived` in a loop for 10 minutes with `./procmon` open | procmon never crashes or freezes. | Task 3 |
| T11 | Ctrl+C in full screen | edge | In `./procmon`, press Ctrl+C | The normal terminal comes back and procmon exits cleanly. | Task 4 |
| T12 | `kill` (SIGTERM) | edge | `./procmon -b > out.txt &`, wait a few seconds, `kill %1`, then `tail -1 out.txt` | procmon stops cleanly; the last line is "exited cleanly after N refreshes". | Task 4 |
| T13 | Small window | edge | Make the terminal window very small, then `./procmon` | The screen still draws (fewer rows) without crashing. | Task 4 |
| T14 | List full | edge | Set `MAX_PROCS` to 10 in `main.c`, `make`, then `./procmon -b -n 1` (set it back to 2048 afterwards) | Third line ends with "Showing 10 of about N (list full)". | Task 4 |
| T15 | Permission denied | edge | On a VM: `sudo mount -o remount,hidepid=1 /proc`, then `./procmon` (undo with `hidepid=0`) | Other users' programs that cannot be read are skipped; procmon keeps running. | Task 1 |
| T16 | Bad `-d` value | error | `./procmon -d abc`, `./procmon -d 2x`, `./procmon -d 0`, each followed by `echo $?` | Error "-d needs seconds between 0.1 and 60". Exit code 2. | Task 4 |
| T17 | Bad `-n` value | error | `./procmon -n abc`, `./procmon -n 3abc`, `./procmon -n 0`, each followed by `echo $?` | Error "-n needs a positive number". Exit code 2. | Task 4 |
| T18 | Unknown option | error | `./procmon -z`, then `echo $?` | Usage message is printed. Exit code 2. | Task 4 |
| T19 | Failure while running | error | Add the temporary fake-failure lines to `refresh_tick`, run `./procmon`, then `echo $?` (remove the lines afterwards) | After about 4 s procmon closes; the error message stays visible on the normal screen. Exit code 1. | Task 4 |
| T20 | Automated tests | normal | `make test` | All test programs pass (`test_system`: 17 passed, 0 failed). | Task 4 |