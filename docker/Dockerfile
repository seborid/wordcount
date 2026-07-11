FROM ubuntu:22.04

LABEL maintainer="wordcount-mpi"
LABEL description="WordCount MPI Experiment with MPICH and OpenBLAS - China Edition"

ENV DEBIAN_FRONTEND=noninteractive

RUN sed -i 's@//.*archive.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list && \
    sed -i 's@//.*security.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list && \
    sed -i 's@//.*ports.ubuntu.com@//mirrors.aliyun.com@g' /etc/apt/sources.list

RUN apt-get update && apt-get install -y \
    wget \
    build-essential \
    openssh-server \
    openssh-client \
    libgomp1 \
    gfortran \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install latest MPICH (4.x series)
WORKDIR /tmp
ARG MPICH_VERSION=4.2.1

# 使用清华大学MPICH镜像
RUN wget https://mirrors.tuna.tsinghua.edu.cn/mpich/downloads/${MPICH_VERSION}/mpich-${MPICH_VERSION}.tar.gz || \
    wget https://www.mpich.org/static/downloads/${MPICH_VERSION}/mpich-${MPICH_VERSION}.tar.gz && \
    tar -xzf mpich-${MPICH_VERSION}.tar.gz && \
    cd mpich-${MPICH_VERSION} && \
    ./configure --prefix=/usr/local/mpich --disable-fortran && \
    make -j$(nproc) && \
    make install && \
    cd / && \
    rm -rf /tmp/mpich-${MPICH_VERSION}*

# Install latest OpenBLAS - 使用GitHub镜像加速
WORKDIR /tmp
ARG OPENBLAS_VERSION=0.3.26

# 使用ghproxy加速GitHub访问
RUN wget https://ghproxy.com/https://github.com/OpenMathLib/OpenBLAS/archive/v${OPENBLAS_VERSION}.tar.gz || \
    wget https://github.com/OpenMathLib/OpenBLAS/archive/v${OPENBLAS_VERSION}.tar.gz && \
    tar -xzf v${OPENBLAS_VERSION}.tar.gz && \
    cd OpenBLAS-${OPENBLAS_VERSION} && \
    make -j$(nproc) && \
    make PREFIX=/usr/local/openblas install && \
    cd / && \
    rm -rf /tmp/OpenBLAS-${OPENBLAS_VERSION}*

# Set up environment variables
ENV PATH="/usr/local/mpich/bin:${PATH}"
ENV LD_LIBRARY_PATH="/usr/local/openblas/lib:${LD_LIBRARY_PATH}"
ENV CPLUS_INCLUDE_PATH="/usr/local/openblas/include:${CPLUS_INCLUDE_PATH}"
ENV MPICH_ROOT=/usr/local/mpich

# Configure SSH for MPI communication
RUN mkdir -p /var/run/sshd \
    && ssh-keygen -A \
    && mkdir -p /root/.ssh \
    && chmod 700 /root/.ssh

# Create application directory
WORKDIR /app
RUN mkdir -p /app/project_file/big_file /app/project_file/small_file

# Expose SSH port
EXPOSE 22

CMD ["/usr/sbin/sshd", "-D", "-e"]
