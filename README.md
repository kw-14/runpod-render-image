# runpod-render-image
Prebuilt RunPod pod image for headless three.js renders: Node 22, Playwright Chromium (headless shell) + system deps,
ffmpeg (NVENC via host driver), Vulkan/ANGLE loader libs, sshd. Only open-source tools; no scenes, models or keys.
Built by GitHub Actions on push to main → `ghcr.io/kw-14/runpod-render:latest`.
Entrypoint `pod_start.sh` adds `$PUBLIC_KEY` to root's authorized_keys and starts sshd. `pod_check.sh` verifies the GPU stack.
