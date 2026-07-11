#!/bin/bash

echo "Starting SSH on worker node $(hostname)..."

# Start SSH and keep running
exec /usr/sbin/sshd -D -e
