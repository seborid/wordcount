#!/bin/bash

# Copy pre-generated SSH keys
mkdir -p /root/.ssh
cp /ssh-keys/id_rsa /root/.ssh/
cp /ssh-keys/id_rsa.pub /root/.ssh/
cp /ssh-keys/authorized_keys /root/.ssh/
chmod 600 /root/.ssh/id_rsa
chmod 644 /root/.ssh/id_rsa.pub
chmod 644 /root/.ssh/authorized_keys

# Allow SSH key authentication and passwordless root login
sed -i 's/#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/PubkeyAuthentication no/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/#PasswordAuthentication no/PasswordAuthentication no/' /etc/ssh/sshd_config
sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config

# Disable host key checking
if ! grep -q "StrictHostKeyChecking" /root/.ssh/config 2>/dev/null; then
    echo "StrictHostKeyChecking no" >> /root/.ssh/config
    echo "UserKnownHostsFile /dev/null" >> /root/.ssh/config
    chmod 600 /root/.ssh/config
fi

echo "SSH setup complete for $(hostname)"
