/* nap.c: a tiny program that waits the given number of seconds, then ends.
 * purpose: to be used in the bash scripts, because different systems use different sleep scripts located in different directories
 * Our test scripts compile it under different names (shortproc, "my (odd) proc"). */
#include <stdlib.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 2) return 1;                      /* no number given */
    double seconds = atof(argv[1]);              /* text -> number, like "0.05" -> 0.05 */
    usleep((useconds_t)(seconds * 1000000));     /* usleep waits in microseconds */
    return 0;
}