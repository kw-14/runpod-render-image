# RunPod render pod image: the open-source toolchain from runpod-bench/pod_setup.sh, prebuilt.
# Contains no scenes, models, keys or app assets; those are uploaded at runtime over SSH.
FROM nvcr.io/nvidia/cuda:12.4.1-base-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive \
    NVIDIA_DRIVER_CAPABILITIES=all \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

RUN apt-get update -qq \
 && apt-get install -y -qq --no-install-recommends ffmpeg curl ca-certificates gnupg openssh-server \
      libegl1 libgl1 libvulkan1 mesa-vulkan-drivers vulkan-tools libgbm1 libnss3 libatk1.0-0 libatk-bridge2.0-0 \
      libcups2 libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libasound2 libpango-1.0-0 \
      libcairo2 fonts-liberation \
 && curl -fsSL https://deb.nodesource.com/setup_22.x | bash - >/dev/null \
 && apt-get install -y -qq --no-install-recommends nodejs \
 && mkdir -p /app /work /run/sshd /etc/vulkan/icd.d \
 && cd /app && npm init -y >/dev/null && npm install --no-audit --no-fund three@0.187.0 playwright-core@1.62.1 \
 && npx playwright-core install --only-shell chromium \
 && npm cache clean --force \
 && apt-get purge -y -qq gnupg && apt-get autoremove -y -qq \
 && rm -rf /var/lib/apt/lists/* /tmp/* /root/.npm \
 && sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin prohibit-password/; s/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config \
 && rm -f /etc/ssh/ssh_host_*

COPY pod_start.sh pod_check.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/pod_start.sh /usr/local/bin/pod_check.sh
WORKDIR /work
EXPOSE 22
CMD ["/usr/local/bin/pod_start.sh"]
