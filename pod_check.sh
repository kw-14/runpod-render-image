#!/bin/bash
# Runtime GPU check for the prebuilt image (replaces pod_setup.sh's install step). Only work left at boot:
# if the host did not inject the NVIDIA GL/Vulkan userspace libs, fetch them for the host driver (same as pod_setup.sh).
set -e
t0=$(date +%s)
DRV=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader | head -1)
GL_STACK=host
if ! ldconfig -p | grep -q libGLX_nvidia.so.0; then
  GL_STACK=baked-$DRV
  cd /tmp && curl -fsSLo nv.run "https://us.download.nvidia.com/XFree86/Linux-x86_64/$DRV/NVIDIA-Linux-x86_64-$DRV.run" \
    || curl -fsSLo nv.run "https://us.download.nvidia.com/tesla/$DRV/NVIDIA-Linux-x86_64-$DRV.run"
  sh nv.run --extract-only --target /tmp/nv >/dev/null
  mkdir -p /opt/nvidia-gl && cd /tmp/nv
  for g in libGLX_nvidia libEGL_nvidia libnvidia-glcore libnvidia-eglcore libnvidia-glsi libnvidia-glvkspirv \
           libnvidia-gpucomp libnvidia-tls libnvidia-rtcore libnvidia-api libnvidia-encode libnvidia-ml; do
    cp -a $g.so.* /opt/nvidia-gl/ 2>/dev/null || true
  done
  cd /opt/nvidia-gl && for f in *.so.$DRV; do b=${f%.$DRV}; ln -sf $f $b.0; ln -sf $f $b.1; done
  echo /opt/nvidia-gl > /etc/ld.so.conf.d/zz-nvidia-gl.conf && ldconfig
  rm -rf /tmp/nv /tmp/nv.run
fi
if [ ! -f /etc/vulkan/icd.d/nvidia_icd.json ] && [ ! -f /usr/share/vulkan/icd.d/nvidia_icd.json ]; then
  echo '{"file_format_version":"1.0.1","ICD":{"library_path":"libGLX_nvidia.so.0","api_version":"1.4"}}' > /etc/vulkan/icd.d/nvidia_icd.json
fi
echo "GL_STACK $GL_STACK DRIVER $DRV GPU $(nvidia-smi --query-gpu=name --format=csv,noheader | head -1)"
vulkaninfo --summary 2>/dev/null | grep -E 'deviceName|driverName' | head -4 || true
echo "NODE $(node -v) FFMPEG $(ffmpeg -version | head -1 | cut -d' ' -f3)"
ffmpeg -hide_banner -encoders 2>/dev/null | grep -c h264_nvenc | sed 's/^/NVENC_LISTED /'
echo "SETUP_DONE $(( $(date +%s) - t0 ))"
