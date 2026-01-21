FROM debian:stable-slim

# Set environment variables for non-interactive installs
ENV DEBIAN_FRONTEND=noninteractive \
    PYTHON_VERSION=3.13.1

# 1. Install build dependencies
# We need these to compile Python's C source code
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libssl-dev \
    zlib1g-dev \
    libncurses5-dev \
    libreadline-dev \
    libsqlite3-dev \
    libgdbm-dev \
    libdb5.3-dev \
    libbz2-dev \
    libexpat1-dev \
    liblzma-dev \
    libffi-dev \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 2. Download and Compile Python
WORKDIR /tmp
RUN wget https://www.python.org/ftp/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz \
    && tar -xf Python-${PYTHON_VERSION}.tgz \
    && cd Python-${PYTHON_VERSION} \
    && ./configure --enable-optimizations --with-lto \
    && make -j$(nproc) \
    && make altinstall \
    && cd / \
    && rm -rf /tmp/Python-${PYTHON_VERSION}*

# 3. Setup Symlinks and PIP
# 'make altinstall' prevents overwriting the default system python binary

RUN ln -s /usr/local/bin/python3.13 /usr/bin/python3 \
    && ln -s /usr/local/bin/pip3.13 /usr/bin/pip


COPY main.py main.py
COPY books/ books/

CMD ["python", "main.py"]
