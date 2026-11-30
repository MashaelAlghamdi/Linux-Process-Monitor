# Linux Process Monitor

A Linux process monitor written in C that reads process and system information directly from the `/proc` filesystem. It shows a live process table (PID, PPID, user, state, CPU%, memory%, name) and a system summary (CPU%, memory, uptime, load averages), with periodic refresh, sorting and filtering.

procmon is written in C using plain terminal escape codes and `termios`.

ICS 433 Lab Project. Team: Afrah Alsubhi, Mashael Alghamdi, Fatemah Almarhoon, Alshayma Alarfaj.

## Project Structure

```text
Linux-Process-Monitor/
├── include/             # Header files (process.h defines the shared data structures)
├── src/
│   ├── collector.c      # Task 1: reads process and system files from /proc
│   ├── parser.c         # Task 1: parses the raw /proc text
│   ├── metrics.c        # Task 2: CPU% and memory% calculations
│   ├── filter_sort.c    # Task 3: filtering and sorting
│   ├── ui.c             # Task 3: terminal display and keyboard input
│   ├── refresh.c        # Task 4: refresh loop and clean shutdown
│   ├── error_handler.c  # Task 4: error codes and input checks
│   └── main.c           # Connects all modules
├── tests/               # One test program per task
├── scripts/             # Load generators and test helpers
├── docs/                # Architecture diagram, /proc field reference, test plan, test results, screenshots, results data
├── Makefile
└── README.md
```

## Requirements

* Linux with `/proc` (tested on Ubuntu 22.04 and 24.04)
* GCC and make (`sudo apt install build-essential`)
* Optional, only for drawing the refresh time graph: Python 3 and matplotlib (`sudo apt install python3-matplotlib`)
* Optional, only for the permission test: `sudo` rights, inside a virtual machine

No other libraries or configuration files are needed. procmon reads its input live from `/proc`; the load scripts below create the test situations.

## How to Build and Run

1. Clone the repo or download the contents as a zip.
2. `cd` into the project directory.
3. Build the monitor: `make`
4. Run it: `./procmon`
5. Remove the built files: `make clean`

Options:

* `./procmon -d <SECONDS>` refreshes every <SECONDS> seconds (allowed range 0.1 to 60, default 2).
* `./procmon -n <COUNT>` quits after <COUNT> refreshes.
* `-b` outputs plaintext instead of the full-screen view (useful for logs and tests)

Note that when procmon runs outside a terminal, it resorts to plain text mode.

## Keyboard Commands

| Key | Action |
|---|---|
| `p` | Sort by PID |
| `c` | Sort by CPU% |
| `m` | Sort by memory% |
| `r` | Reverse the sort direction |
| `n` | Filter by process name |
| `u` | Filter by user or UID |
| `s` | Filter by state (for example `R`, `S`, `Z`) |
| `x` | Clear all filters |
| `f` | Switch NAME column between the process name and the full command line |
| Arrow keys | Scroll |
| `q` or `Ctrl+C` | Quit |

In a filter prompt, press Enter to apply or Esc to cancel.

## Running the Tests

```bash
make test
```

To remove the built files, run `make clean`.

## Load Scripts

The scripts in `scripts/` set up the environments for the tests and for the demo. Run them in a new terminal window while `./procmon` is running. Make them executable first with `chmod +x scripts/*`.

| Script | What it does |
|---|---|
| `cpu_load` | Starts one CPU heavy process (`yes > /dev/null`) |
| `mem_load` | Starts a Python process holding about 500 MB of memory |
| `many_procs N` | Starts N sleeping processes (`sleep 300`) |
| `zombie` | Creates a zombie process (state Z) |
| `odd_name` | Starts a process named `my (odd) proc` (spaces and brackets in the name) |
| `short_lived N` | Starts N programs that each live 0.05 s |
| `nap.c` | Small helper program compiled by `odd_name` and `short_lived` |
| `stop_all` | Stops everything the scripts above started |

## Test and Measurement Scripts

| Script | What it does |
|---|---|
| `stability_test.sh [MINUTES] [INTERVAL]` | Runs procmon for a long time under load (default 10 min at 0.5 s) and reports PASS or FAIL. `--load-only` starts only the load |
| `measure_missed` | Counts how many of 100 short lived programs procmon sees at 0.1, 0.5 and 2 s |
| `measure_overhead.sh [WARMUP]` | Measures procmon's own CPU and memory at 0.5, 2 and 5 s; saves `docs/results/overhead.csv` |
| `measure_refresh_time.sh [REPEAT]` | Times one refresh with 0, 100, 500 and 1000 extra processes; saves `docs/results/refresh_time.csv` |
| `plot_refresh_time.py` | Draws `docs/results/refresh_time.png` from the CSV (needs matplotlib) |
| `permission_test.sh [USER]` | Run with `sudo`, inside a VM only. Remounts `/proc` with `hidepid=1`, checks that procmon skips unreadable processes, then restores `/proc` |

Note: the two `measure_*.sh` scripts overwrite the files in `docs/results/`, which hold the values used in the report.

## Documentation

| File | Contents |
|---|---|
| `docs/architecture.png` (`.drawio` source) | Module and data flow diagram |
| `docs/proc_fields.md` | Every `/proc` field procmon reads, with units and sources |
| `docs/test_plan.md` | The 23 normal, edge and error test scenarios |
| `docs/test_results.md` | Results of each test, with the screenshots `docs/image*.png` |
| `docs/results/` | Measurement data used in the report |

## Notes and Limitations

* The first refresh shows CPU% as N/A because CPU usage needs two samples.
* CPU% considers all the cores as 100% (CPU using one core out of a four-core computer is 25%).
  `top` considers one core as 100%, so the `top` output should be divided by the number of cores (`nproc`) to match.
* Values that cannot be read (for example, memory of kernel threads) are shown as N/A.
* Processes with very short life-spans are likely to begin and terminate between two samples and thus not appear.
* A maximum of 2048 processes are displayed; if the list gets full, an appropriate message appears on the screen.
* Procmon ignores processes which it does not have access to read (for example, with the use of `hidepid`).