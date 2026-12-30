#!/bin/bash
# Container entrypoint: install the PUBLIC_KEY RunPod passes in, start sshd, stay alive.
mkdir -p /root/.ssh && chmod 700 /root/.ssh
[ -n "$PUBLIC_KEY" ] && echo "$PUBLIC_KEY" >> /root/.ssh/authorized_keys && chmod 600 /root/.ssh/authorized_keys
# Keep the RunPod env (NVIDIA_*, RUNPOD_*) visible to SSH sessions.
env | grep -E '^(NVIDIA_|RUNPOD_|CUDA_|PUBLIC_KEY=)' | grep -v '^PUBLIC_KEY=' | sed 's/^/export /' > /etc/profile.d/pod_env.sh
ssh-keygen -A >/dev/null 2>&1
/usr/sbin/sshd
exec sleep infinity
