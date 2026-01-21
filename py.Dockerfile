# --- STAGE 1: THE BUILDER ---
FROM debian:stable-slim AS builder

# Set environment variables for non-interactive installs
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHON_VERSION=3.13.1

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential libssl-dev zlib1g-dev libffi-dev wget ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /tmp
RUN wget https://www.python.org/ftp/python/3.13.1/Python-3.13.1.tgz \
    && tar -xf Python-${PYTHON_VERSION}.tgz \
    && cd Python-${PYTHON_VERSION} \
    && ./configure --prefix=/opt/python3.13 --enable-optimizations \
    && make -j$(nproc) \
    && make altinstall

# --- STAGE 2: THE FINAL RUNTIME ---
FROM debian:stable-slim

# Copy ONLY the compiled Python folder from the builder stage
COPY --from=builder /opt/python3.13 /opt/python3.13

# Setup the PATH so the system finds our new Python
ENV PATH="/opt/python3.13/bin:$PATH"

# Install only the bare minimum runtime libraries (no compilers!)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libssl3 \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s /opt/python3.13/bin/python3.13 /usr/local/bin/python



COPY main.py main.py
COPY books/ books/

CMD ["python", "main.py"]
