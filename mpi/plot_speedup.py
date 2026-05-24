import argparse
import csv
from pathlib import Path

import matplotlib.pyplot as plt


def amdahl_speedup(process_count: int, parallel_fraction: float) -> float:
    return 1.0 / ((1.0 - parallel_fraction) + parallel_fraction / process_count)


def read_results(path: Path) -> list[dict[str, float]]:
    with path.open("r", encoding="utf-8") as file:
        reader = csv.DictReader(file)
        return [
            {
                "processes": float(row["processes"]),
                "average_time": float(row["average_time"]),
                "speedup": float(row["speedup"]),
            }
            for row in reader
        ]


def estimate_parallel_fraction(speedup_at_max_p: float, max_processes: float) -> float:
    if speedup_at_max_p <= 1.0:
        return 0.0

    numerator = 1.0 - 1.0 / speedup_at_max_p
    denominator = 1.0 - 1.0 / max_processes
    return max(0.0, min(1.0, numerator / denominator))


def plot(rows: list[dict[str, float]], output_path: Path) -> None:
    processes = [int(row["processes"]) for row in rows]
    measured_speedup = [row["speedup"] for row in rows]

    parallel_fraction = estimate_parallel_fraction(measured_speedup[-1], processes[-1])
    theoretical_speedup = [
        amdahl_speedup(process_count, parallel_fraction)
        for process_count in processes
    ]

    plt.figure(figsize=(8, 5))
    plt.plot(processes, measured_speedup, marker="o", label="Measured speedup")
    plt.plot(processes, theoretical_speedup, marker="s", label="Amdahl speedup")
    plt.xlabel("Number of MPI processes")
    plt.ylabel("Speedup")
    plt.title(f"MPI Speedup Comparison, estimated f={parallel_fraction:.3f}")
    plt.xticks(processes)
    plt.grid(True, linestyle="--", alpha=0.5)
    plt.legend()
    plt.tight_layout()
    plt.savefig(output_path, dpi=160)

    print(f"estimated_parallel_fraction={parallel_fraction:.6f}")
    print(f"saved_plot={output_path}")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Plot measured and Amdahl speedup.")
    parser.add_argument("--input", default="benchmark_results.csv")
    parser.add_argument("--output", default="speedup.png")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    rows = read_results(Path(args.input))
    plot(rows, Path(args.output))


if __name__ == "__main__":
    main()
