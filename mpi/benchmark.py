import argparse
import re
import statistics
import subprocess
from pathlib import Path


TIME_PATTERN = re.compile(r"time_seconds=([0-9.]+)")


def run_command(command: list[str]) -> float:
    completed = subprocess.run(command, check=True, text=True, capture_output=True)
    print(completed.stdout.strip())

    match = TIME_PATTERN.search(completed.stdout)
    if not match:
        raise RuntimeError(f"Cannot parse time_seconds from command output: {' '.join(command)}")

    return float(match.group(1))


def benchmark(processes: list[int], steps: int, repeats: int) -> list[dict[str, float]]:
    rows = []

    for process_count in processes:
        times = []
        for run_index in range(repeats):
            print(f"Running p={process_count}, repeat={run_index + 1}/{repeats}")
            command = [
                "mpirun",
                "-n",
                str(process_count),
                "python",
                "mpi_integral.py",
                "--steps",
                str(steps),
            ]
            times.append(run_command(command))

        average_time = statistics.mean(times)
        rows.append(
            {
                "processes": process_count,
                "average_time": average_time,
            }
        )

    baseline = rows[0]["average_time"]
    for row in rows:
        row["speedup"] = baseline / row["average_time"]

    return rows


def write_csv(rows: list[dict[str, float]], output_path: Path) -> None:
    lines = ["processes,average_time,speedup"]
    for row in rows:
        lines.append(
            f"{int(row['processes'])},{row['average_time']:.6f},{row['speedup']:.6f}"
        )

    output_path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Benchmark MPI numerical integration.")
    parser.add_argument("--steps", type=int, default=10_000_000)
    parser.add_argument("--repeats", type=int, default=3)
    parser.add_argument("--output", default="benchmark_results.csv")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    rows = benchmark(processes=[1, 2, 4], steps=args.steps, repeats=args.repeats)
    output_path = Path(args.output)
    write_csv(rows, output_path)
    print(f"Saved benchmark results to {output_path}")


if __name__ == "__main__":
    main()
