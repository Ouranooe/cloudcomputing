FROM python:3.11-slim

WORKDIR /opt/mpi

RUN apt-get update \
    && apt-get install -y --no-install-recommends openmpi-bin libopenmpi-dev gcc \
    && rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir mpi4py matplotlib

COPY . .

CMD ["mpirun", "-n", "4", "python", "mpi_integral.py"]
