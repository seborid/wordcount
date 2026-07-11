#!/bin/bash

set -e

echo "Starting SSH on master node..."
/usr/sbin/sshd -D -e &
SSH_PID=$!
trap 'kill "$SSH_PID" 2>/dev/null || true' EXIT

# Wait for SSH to start
sleep 2

# Wait for worker nodes to be ready (SSH keys are pre-configured)
echo "Waiting for worker nodes to be ready..."
for node in node2 node3 node4; do
    until ssh -o StrictHostKeyChecking=no -o ConnectTimeout=2 root@$node "echo $node is ready" >/dev/null 2>&1; do
        echo "Waiting for $node..."
        sleep 2
    done
done

echo "All nodes are ready!"

# Compile wordcount inside the container to avoid stale host binaries.
cd /app
echo "Compiling wordcount..."
make clean && make

# Run wordcount
echo "=========================================="
echo "Running Wordcount"
echo "=========================================="
MPI_PROCESSES=${MPI_PROCESSES:-4}
set +e
mpirun --hostfile /app/hostfile -np "$MPI_PROCESSES" ./wordcount
EXIT_CODE=$?
set -e

echo "=========================================="
echo "Wordcount completed with exit code: $EXIT_CODE"
echo "=========================================="

exit $EXIT_CODE
