import argparse
from array import array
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
    parser = argparse.ArgumentParser(description="MPI nonblocking numerical integration for pi.")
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

    if rank == 0:
        partial_totals = [local_total]
        receive_buffers = [array("d", [0.0]) for _ in range(1, size)]
        requests = []

        for source_rank, buffer in zip(range(1, size), receive_buffers):
            # Irecv：rank 0 非阻塞接收其他进程发送的 local_total，数据流向为 source_rank -> rank 0。
            request = comm.Irecv(buffer, source=source_rank, tag=100)
            requests.append(request)

        MPI.Request.Waitall(requests)
        partial_totals.extend(buffer[0] for buffer in receive_buffers)

        total = sum(partial_totals)
        result = total * step
    else:
        send_buffer = array("d", [local_total])
        # Isend：非 root 进程把自己的 local_total 非阻塞发送给 rank 0，数据流向为 rank -> rank 0。
        request = comm.Isend(send_buffer, dest=0, tag=100)
        request.Wait()
        result = None

    elapsed = time.perf_counter() - start_time

    # Reduce：每个进程把 elapsed 汇总给 rank 0，rank 0 取最大值作为整体并行运行时间。
    max_elapsed = comm.reduce(elapsed, op=MPI.MAX, root=0)

    if rank == 0:
        print("mode=mpi_nonblocking")
        print(f"processes={size}")
        print(f"steps={args.steps}")
        print(f"pi={result:.12f}")
        print(f"time_seconds={max_elapsed:.6f}")


if __name__ == "__main__":
    main()
