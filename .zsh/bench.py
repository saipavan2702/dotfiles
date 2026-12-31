"""Measure the time until a login shell can run its first command."""

import math
import statistics
import subprocess
import sys
import time

USAGE = "Run zsh-bench [1-200] in a terminal"


def measure_startup_ms():
    start = time.perf_counter()
    result = subprocess.run(
        ["/bin/zsh", "-lic", "print -r -- BENCH_READY"],
        stdout=subprocess.PIPE,
        timeout=10,
        check=True,
    )
    elapsed_ms = 1000 * (time.perf_counter() - start)
    if b"BENCH_READY" not in result.stdout.splitlines():
        sys.exit("Shell startup did not complete")
    return elapsed_ms


def main():
    if len(sys.argv) > 2 or not sys.stdin.isatty():
        sys.exit(USAGE)
    try:
        count = int(sys.argv[1]) if len(sys.argv) == 2 else 30
    except ValueError:
        sys.exit(USAGE)
    if not 1 <= count <= 200:
        sys.exit(USAGE)

    measure_startup_ms()  # Warm up caches before collecting samples.
    samples = sorted(measure_startup_ms() for _ in range(count))
    p95 = samples[math.ceil(0.95 * count) - 1]
    print(
        f"{count} warm login shells (ms)  median {statistics.median(samples):.1f}"
        f"  p95 {p95:.1f}  min {samples[0]:.1f}  max {samples[-1]:.1f}"
    )


if __name__ == "__main__":
    main()
