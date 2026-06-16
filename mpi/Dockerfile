FROM python:3.11-slim

RUN apt-get update && apt-get install -y \
    openmpi-bin \
    libopenmpi-dev \
    openssh-server \
    gcc \
    g++ \
    && mkdir -p /var/run/sshd \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir mpi4py numpy

WORKDIR /app

ENV OMPI_ALLOW_RUN_AS_ROOT=1
ENV OMPI_ALLOW_RUN_AS_ROOT_CONFIRM=1

CMD ["python", "-c", "from mpi4py import MPI; print('mpi4py ok, rank', MPI.COMM_WORLD.Get_rank())"]