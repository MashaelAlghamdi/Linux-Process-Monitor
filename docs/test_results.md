# procmon Test Results

Tests follow `docs/test_plan.md`. Load scripts are in `scripts/`, and `scripts/stop_all` was run between tests.

**Date:** _November 29th_

## 1. Results

| ID | Test | Result | What happened |
|---|---|---|---|
| T1 | Normal load on system | Pass | First screen before any refreshes shows N/A CPU measurments because it has no other snapshots to compare with ![alt text](image-21.png)List is shown correctly, all processes are showing ![alt text](image.png) |
| T2 | Keys | Pass | (p) sorts by pid correctly ![alt text](image-2.png) (c) sorts by CPU usage correctly ![alt text](image-3.png) (m) sorts by memory usage correctly ![alt text](image-4.png) (r) on pid sorts in descending order correctly ![alt text](image-6.png) (r) on CPU usage sorts in ascending order correctly ![alt text](image-7.png) (r) on memory usage sorts in ascending order correctly ![alt text](image-5.png) (n) shows prompt for entering proccess NAME to match ![alt text](image-8.png) (Enter after the n just now) Shows all processes that have the string entered as part of or all of its name. On the top of the program, it shows how many matches were found, and what the filter was ![alt text](image-9.png) (n) if no processes match, it shows so without error ![alt text](image-10.png) (n) another example with less matches ![alt text](image-11.png) (u) shows the prompt for entering a user string to match with the USER column of the processes ![alt text](image-13.png) (Enter after the u just now) only shows processes from USER root ![alt text](image-14.png) (n) with the user filter, we can also use the name filter to have the two filters work together, now only processes from the USER root and NAME that contains the string system will show ![alt text](image-15.png) (s) shows the prompt for entering filter by state(case insensitive) ![alt text](image-16.png) (Enter after the s just now) shows the processes of running state ![alt text](image-17.png) (n, u, s) you can also apply all three filters at once ![alt text](image-18.png) (x) to clear all the current filters applied ![alt text](image-19.png) (q) exits cleanly, showing number of refreshes ![alt text](image-20.png)|
| T3 | Plain mode | Pass | Output of procmon refreshed exactly 3 times and the text still stayed after completion and the exit code was 0, meaning no error was found ![alt text](image-22.png) |
| T4 | CPU-heavy program | Pass | The script ran process yes and when sorted by CPU usage, it was shown on the very top ![alt text](image-23.png) No crashing or error. Exists cleanly ![alt text](image-24.png)|
| T5 | Memory-heavy program | Pass | python3 process is on the top with 1.5% memory usage ![alt text](image-25.png) exited cleanly with no crashes or errors ![alt text](image-26.png)|
| T6 | Many programs | Pass | Procmon can handle the large number of processes (in this test, 1000 extra) without error, crash or apparent slowdown ![alt text](image-27.png) Exited cleanly ![alt text](image-28.png) The difference of time it took when procmon was seeing ~50 or ~1000 processes was hardly different ![alt text](image-29.png)|
| T7 | Zombie | Pass | Shows the zombie process in the last column, it takes up no memory, it's parent is still not terminated ![alt text](image-30.png) after its parent terminates, it terminates as well and is no longer shown. No crashes, no errors ![alt text](image-31.png) |
| T8 | Strange name | Pass | It shows the file with the odd name(with the spaces and brackets) cleany and correctly ![alt text](image-32.png) No error or crash, exits cleanly ![alt text](image-33.png) |
| T9 | Very short programs | Pass | No crash or error, but some are missed if they start and end between refreshes ![alt text](image-34.png)
| T10 | Programs ending while being read (10 min) | Pass | Exit code 0 and zero error lines ![alt text](image-35.png) |
| T11 | Ctrl+C in full screen | Pass | Exits cleanly with no errors, returns 0 |
| T12 | `kill` (SIGTERM) | Pass | Even with the kill keyword, it exits cleanly ![alt text](image-36.png) |
| T13 | Small window | Pass | Even with a very small terminal window, procmon does not crash, it shows fewer rows ![alt text](image-37.png) Going smaller, the top UI is not visible, but procmon does not crash or throw errors ![alt text](image-38.png) Going even smaller makes only the key commands visible, procmon still does not crash or throw errors ![alt text](image-39.png) Upon the next refresh, if the window size is made bigger, the UI and the list can be seen fully again |
| T14 | List full | Pass | It shows that the list is full, and states how many processes are listed, i.e. it does not show all, but only what's within procmon's limit, which is set in main.c ![alt text](image-40.png) |
| T15 | Permission denied | Pass | Unreadable processes skipped, procmon did not crash ![alt text](image-41.png) |
| T16 | Bad `-d` value | Pass | Proper error messages are displayed, exited with error code 2 ![alt text](image-42.png)|
| T17 | Bad `-n` value | Pass | Proper error messages are displayed, exited with error code 2 ![alt text](image-43.png) |
| T18 | Unknown option | Pass | An appropriate error message was shown, exited with error code 2 ![alt text](image-44.png) |
| T19 | Failure while running | Pass | The error message is visible on the normal screen after the full screen has closed, exited with code 1 ![alt text](image-45.png) |
| T20 | Automated tests | Pass | Output shows all 4 test programs passed ![alt text](image-47.png) ![alt text](image-48.png) ![alt text](image-49.png) |
| T21 | Accuracy vs top and ps | Pass | CPU readings comparison ![alt text](image-50.png) Memory readings comparison ![alt text](image-51.png) |
| T22 | procmon's own overhead | Pass | Output of the measure_overhead script ![alt text](image-52.png) |
| T23 | Refresh time vs number of programs | Pass | Refresh time measurment ![alt text](image-53.png) |


## 2. Limitations

1. **Very short programs can be missed.** procmon looks once per refresh, so a program that starts and ends between two looks is never seen.
2. **The first screen has no CPU %.** CPU % compares two readings, so the first refresh can only show N/A.
3. **CPU % is not the same scale as top.** procmon counts all cores together as 100 %; top counts one core as 100 %. On 4 cores, top's 100 % is procmon's 25 %. Both are correct.
4. **CPU % is an average over the refresh interval.** A short burst of activity is spread over the whole interval, so it can look smaller than it was.
5. **At most 2048 programs are listed.** Above that, the status line says "list full" with about how many are really running.
6. **Programs procmon may not read are skipped.** When /proc hides other users' programs, they do not appear in procmon's list.
7. **Memory % can double-count shared memory.** RSS includes memory shared between programs (such as common libraries), so adding up everyone's MEM % can give more than the real total.
8. **Linux only.** procmon reads /proc, which only Linux has.