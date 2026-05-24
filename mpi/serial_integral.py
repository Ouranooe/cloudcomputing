import argparse
import time


def f(x: float) -> float:
    return 4.0 / (1.0 + x * x)


def integrate(num_steps: int) -> float:
    step = 1.0 / num_steps
    total = 0.0

    for i in range(num_steps):
        x = (i + 0.5) * step
        total += f(x)

    return total * step


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Serial numerical integration for pi.")
    parser.add_argument("--steps", type=int, default=10_000_000)
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    start_time = time.perf_counter()
    result = integrate(args.steps)
    elapsed = time.perf_counter() - start_time

    print(f"mode=serial")
    print(f"steps={args.steps}")
    print(f"pi={result:.12f}")
    print(f"time_seconds={elapsed:.6f}")


if __name__ == "__main__":
    main()
