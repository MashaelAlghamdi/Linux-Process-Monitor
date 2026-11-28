# /proc fields used by procmon

This file lists every `/proc` file and field that procmon reads, what each one means,
its unit, and where we use it. Reading happens in `src/collector.c`, parsing in
`src/parser.c`, and the values are stored in the structs of `include/process.h`.

`/proc` is a virtual filesystem: the files are not stored on disk. The kernel creates
their text each time a program reads them, so every read is a fresh snapshot.

Clock ticks: CPU times are counted in clock ticks (USER_HZ). The number of ticks per
second is `sysconf(_SC_CLK_TCK)` (`getconf CLK_TCK`), which is 100 on most systems,
so 1 tick = 10 ms. procmon never converts ticks to seconds, because CPU% only needs the
ratio of two tick differences.

## 1. /proc/[pid]/stat (one line per process)

Example: `3876 (cat) R 3865 3876 3865 0 -1 ... 0 0 ... 40727 ...`

The name is read from between the first `(` and the last `)`, so names that contain
spaces or brackets (for example `my (odd) proc`) are still parsed correctly. Field
numbers below count from 1 as in `man 5 proc_pid_stat`.

| Field (no.) | Unit | Meaning | Where we use it |
|---|---|---|---|
| pid (1) | number | Process ID | `Process.pid`; checked against the folder name |
| comm (2) | text, at most 15 chars | Name of the executable, cut to 15 characters by the kernel | `Process.name`, NAME column |
| state (3) | one letter | R running, S sleeping (interruptible), D disk sleep (uninterruptible), Z zombie, T stopped, t tracing stop, X dead, I idle kernel thread | `Process.state`, S column and the state filter |
| ppid (4) | number | PID of the parent process | `Process.ppid`, PPID column |
| utime (14) | clock ticks | CPU time spent in user mode since the process started (includes guest time) | `utime_ticks`, part of `cpu_time_ticks` |
| stime (15) | clock ticks | CPU time spent in kernel mode since the process started | `stime_ticks`, part of `cpu_time_ticks` |
| starttime (22) | clock ticks after boot | When the process started | `starttime_ticks`; metrics compares it between samples to detect a reused PID |

Fields 5 to 13 and 16 to 21 are skipped (some of them can be negative, so we only
check that they are present). `cpu_time_ticks = utime + stime`.

## 2. /proc/[pid]/status (one "Key: value" per line)

| Field | Unit | Meaning | Where we use it |
|---|---|---|---|
| Uid | number | Four user IDs: real, effective, saved set, filesystem. We take the first (real UID) | `Process.uid`, USER column (name looked up with `getpwuid`) and the user filter |
| VmRSS | kB | Resident set size: physical memory the process is using now (RssAnon + RssFile + RssShmem) | `Process.rss_kb`, MEM% = rss_kb / MemTotal x 100 |

Kernel threads have no `VmRSS` line, so `rss_kb` stays `-1` (not available) and MEM%
is shown as N/A. If `Uid` is missing the whole record is rejected.

## 3. /proc/[pid]/cmdline (binary)

| Field | Unit | Meaning | Where we use it |
|---|---|---|---|
| arguments | text, NUL separated | The full command line (argv). Each argument ends with a `\0` byte | `Process.cmdline` (up to 4095 chars), shown in the NAME column after pressing `f` |

The `\0` bytes are turned into spaces and non printable bytes into `?`. The file is
empty for kernel threads and zombies, so it is optional: an empty or unreadable
cmdline does not drop the process.

## 4. /proc/stat (system wide CPU counters)

Only the first line (`cpu `, the sum over all cores) is read. Example:
`cpu  1029 0 599 79412 99 0 53 54 0 0`

| No. | Field | Unit | Meaning | Used in total? | Used in idle? |
|---|---|---|---|---|---|
| 1 | user | ticks | Time in user mode | yes | no |
| 2 | nice | ticks | Time in user mode with low priority (niced) | yes | no |
| 3 | system | ticks | Time in kernel mode | yes | no |
| 4 | idle | ticks | Time in the idle task | yes | yes |
| 5 | iowait | ticks | Idle time while waiting for I/O to finish | yes | yes |
| 6 | irq | ticks | Time servicing hardware interrupts | yes | no |
| 7 | softirq | ticks | Time servicing software interrupts | yes | no |
| 8 | steal | ticks | Time taken by other virtual machines (when we run inside a VM) | yes | no |
| 9 | guest | ticks | Time running a virtual CPU for a guest OS | **no** (already inside user) | no |
| 10 | guest_nice | ticks | Time running a niced guest | **no** (already inside nice) | no |

`SystemInfo.total_cpu_ticks` = sum of fields 1 to 8.
`SystemInfo.idle_cpu_ticks` = idle + iowait.
System CPU% = (1 - delta idle / delta total) x 100, and process CPU% =
delta process ticks / delta total ticks x 100. Both need two samples.

Phase 3 fix: before, fields 9 and 10 were added to the total too. The kernel already
adds guest time to user and guest_nice time to nice, so that time was counted twice
and every CPU% came out too small on machines that run virtual machines. Older kernels
print only 4 numbers; then all of them are used.

## 5. /proc/meminfo

| Field | Unit | Meaning | Where we use it |
|---|---|---|---|
| MemTotal | kB | Total usable RAM (physical RAM minus reserved memory and the kernel code) | `memory_total_kb`; denominator of MEM% |
| MemAvailable | kB | Estimate of memory available for starting new programs without swapping (Linux 3.14 and later) | `memory_available_kb`; system memory used = MemTotal - MemAvailable |

Both lines are required; if either is missing, system collection fails.

## 6. /proc/uptime

Example: `407.26 794.12`

| Field | Unit | Meaning | Where we use it |
|---|---|---|---|
| 1st number | seconds | Time since the system booted | `uptime_seconds`, "Uptime" in the summary line |
| 2nd number | seconds | Idle time summed over all cores | not used |

## 7. /proc/loadavg

Example: `0.02 0.01 0.00 1/106 3872`

| Field | Unit | Meaning | Where we use it |
|---|---|---|---|
| 1st, 2nd, 3rd | runnable tasks (average) | Load average over the last 1, 5 and 15 minutes | `load_average[0..2]`, "Load" in the summary line |
| 4th | count/count | Tasks runnable now / total tasks | not used |
| 5th | number | Most recently created PID | not used |

## 8. /proc directory itself

`opendir("/proc")` lists entries; only names made of digits are processes.
`collect_processes` stops at `MAX_PROCS` (2048); if the list is full,
`count_process_ids` counts all numeric entries so the screen can say
"showing first 2048 of about N processes".

## Sources

* Linux man pages: proc_pid_stat(5), proc_pid_status(5), proc_stat(5), proc_meminfo(5),
  proc_uptime(5), proc_loadavg(5) (https://man7.org/linux/man-pages/)
* The Linux kernel documentation, "The /proc Filesystem"
  (https://www.kernel.org/doc/html/latest/filesystems/proc.html)
* Guest time inside user and nice: kernel patch "cgroup: Fix 'usage_usec' time in root's
  cpu.stat" by A. Ryabinin, 2021 (https://lore.kernel.org/lkml/87tup9l98x.fsf@oracle.com/t/)
