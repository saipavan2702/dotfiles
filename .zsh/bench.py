"""Time login-interactive shell startup through execution of the first command."""
import math, os, statistics, subprocess, sys, time

count = int(sys.argv[1]) if len(sys.argv) == 2 else 30
if len(sys.argv) > 2 or not 1 <= count <= 200 or not os.isatty(0):
    sys.exit("Run zsh-bench [1-200] in a terminal")
samples = []
for _ in range(count + 1):
    start = time.perf_counter()
    result = subprocess.run(["/bin/zsh", "-lic", "print -r -- BENCH_READY"],
                            stdout=subprocess.PIPE, timeout=10, check=True)
    samples.append(1000 * (time.perf_counter() - start))
    if b"BENCH_READY" not in result.stdout.splitlines():
        sys.exit("Shell startup did not complete")
samples = sorted(samples[1:])
print(f"{count} warm login shells (ms)  median {statistics.median(samples):.1f}"
      f"  p95 {samples[math.ceil(.95 * count)-1]:.1f}"
      f"  min {samples[0]:.1f}  max {samples[-1]:.1f}")
