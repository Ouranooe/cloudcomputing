import argparse
import time

from mpi4py import MPI


def f(x: float) -> float:
    return 4.0 / (1.0 + x * x)


def integrate_range(start_index: int, end_index: int, step: float) -> float:
    local_total = 0.0

    for i in range(start_index, end_index):
        x = (i + 0.5) * step
        local_total += f(x)

    return local_total


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="MPI numerical integration for pi.")
    parser.add_argument("--steps", type=int, default=10_000_000)
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    comm = MPI.COMM_WORLD
    rank = comm.Get_rank()
    size = comm.Get_size()

    step = 1.0 / args.steps
    chunk_size = args.steps // size
    remainder = args.steps % size

    start_index = rank * chunk_size + min(rank, remainder)
    end_index = start_index + chunk_size + (1 if rank < remainder else 0)

    comm.Barrier()
    start_time = time.perf_counter()

    local_total = integrate_range(start_index, end_index, step)

    # Reduce：每个进程把自己的 local_total 发送给 rank 0，rank 0 汇总得到 total。
    total = comm.reduce(local_total, op=MPI.SUM, root=0)

    elapsed = time.perf_counter() - start_time

    # Reduce：每个进程把自己的 elapsed 发送给 rank 0，rank 0 取最大值作为并行运行时间。
    max_elapsed = comm.reduce(elapsed, op=MPI.MAX, root=0)

    if rank == 0:
        result = total * step
        print("mode=mpi_blocking")
        print(f"processes={size}")
        print(f"steps={args.steps}")
        print(f"pi={result:.12f}")
        print(f"time_seconds={max_elapsed:.6f}")


if __name__ == "__main__":
    main()
