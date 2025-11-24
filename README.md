# Ubuntu 24.04 Desktop with noVNC, NVIDIA GPU, Vulkan & USB Passthrough

A Docker environment running Ubuntu 24.04 with desktop GUI access via web browser (noVNC), NVIDIA GPU acceleration, Vulkan graphics API support, and USB device passthrough capabilities.

## Features

- 🖥️ **Desktop GUI Access**: Web-based desktop via noVNC (no VNC client needed)

- 🎮 **NVIDIA GPU Support**: Full GPU acceleration with CUDA toolkit
- 🎨 **Vulkan API**: Complete Vulkan graphics API support for modern graphics applications
- 🔌 **USB Passthrough**: Direct USB device access from host machine

- 🪟 **XFCE Desktop**: Lightweight and responsive desktop environment
- 🌐 **Web Browser**: Firefox pre-installed for web browsing


## Prerequisites

### Host System Requirements


1. **Docker & Docker Compose**

   ```bash
   docker --version
   docker-compose --version
   ```

2. **NVIDIA Docker Runtime** (for GPU support)

   ```bash
   # Install NVIDIA Container Toolkit
   distribution=$(. /etc/os-release;echo $ID$VERSION_ID)
   curl -s -L https://nvidia.github.io/nvidia-docker/gpgkey | sudo apt-key add -
   curl -s -L https://nvidia.github.io/nvidia-docker/$distribution/nvidia-docker.list | sudo tee /etc/apt/sources.list.d/nvidia-docker.list
   sudo apt-get update
   sudo apt-get install -y nvidia-container-toolkit
   sudo systemctl restart docker
   ```

3. **NVIDIA Drivers** (on host)

   ```bash
   nvidia-smi  # Should show your GPU
   ```



4. **Permissions** (for USB passthrough)
   - User must be in `docker` group
   - May need root/sudo for certain USB devices

## Quick Start


### 1. Build and Start Container

```bash
# Clone or navigate to the project directory
cd nvidia-vulkan-kasm-gui

# Build and start the container
docker-compose up -d

# View logs
docker-compose logs -f
```

### 2. Access Desktop



Open your web browser and navigate to:

```text
http://localhost:6901
```

**Default VNC Password**: `ubuntu`

### 3. Stop Container

```bash
docker-compose down
```

## Configuration

### Custom Display Resolution

Edit `docker-compose.yml`:

```yaml
environment:
   - VNC_RESOLUTION=2560x1440  # Change to your preferred resolution
```

### USB Device Passthrough

#### Option 1: Pass All USB Devices (Less Secure)

Uncomment in `docker-compose.yml`:

```yaml
devices:
   - /dev/bus/usb:/dev/bus/usb
```

#### Option 2: Pass Specific USB Devices (Recommended)

1. Find your USB device on the host:

   ```bash
   lsusb
   # Example output: Bus 001 Device 005: ID 046d:c52b Logitech, Inc.
   ```

2. Add specific device to `docker-compose.yml`:

   ```yaml
   devices:
     - /dev/bus/usb/001/005:/dev/bus/usb/001/005
   ```

#### Check USB Devices in Container


```bash
docker-compose exec nvidia-vulkan-ubuntu-sandbox /bin/bash /usr/local/bin/check-usb.sh
```

### Runtime & Resource Tuning

- `runtime: nvidia` is already enabled so the container always uses the NVIDIA Container Toolkit.
- Shared memory defaults to `4gb`; bump it further if VR runtimes complain about swap-chain allocation.
- `ulimits.memlock=-1` keeps pinned GPU buffers from failing; the raised `nofile` limit (1,048,576) helps simulators that open many sockets/log files.
- `group_add: dialout` lets the `ubuntu` user talk to USB serial/IMU adapters. Add more groups (e.g., `input`) if your hardware requires them.
- Keep `QT_X11_NO_MITSHM=1` when using large `shm_size` values to avoid MIT-SHM warnings.

### Audio Forwarding (Optional)

1. On a Linux host, un-comment the two PulseAudio bind-mount lines in `docker-compose.yml` and ensure `${XDG_RUNTIME_DIR}` is exported before running `docker-compose up`.
2. Confirm the host has a `~/.config/pulse` folder so the bind mount succeeds.
3. Inside the container, the predefined `PULSE_SERVER=unix:/run/user/1000/pulse/native` environment variable points apps at the forwarded socket.
4. For Windows hosts, use WSL/ALSA bridges (e.g., `VcXsrv + PulseAudio`) and map those sockets instead.

### GPU and Vulkan Testing

Test GPU and Vulkan functionality:

```bash
docker-compose exec nvidia-vulkan-ubuntu-sandbox /bin/bash /usr/local/bin/test-gpu.sh
```

Expected output should show:

- ✓ NVIDIA GPU detected
- ✓ Vulkan support available
- ✓ DRI devices present

## File Structure

```text
nvidia-vulkan-kasm-gui/
├── Dockerfile              # Main container image definition
├── docker-compose.yml      # Container orchestration configuration
├── supervisord.conf        # Process management for VNC, X server, desktop
├── start-desktop.sh        # Desktop initialization script
├── check-usb.sh           # USB device monitoring utility
├── test-gpu.sh            # GPU and Vulkan testing utility
├── shared/                # Host-container shared directory
└── README.md              # This file
```

## Troubleshooting

### Issue: No GPU detected

**Solution:**

1. Verify NVIDIA drivers on host: `nvidia-smi`
2. Check NVIDIA Container Toolkit: `docker run --rm --gpus all nvidia/cuda:11.0-base nvidia-smi`
3. Ensure `deploy.resources.reservations.devices` is configured in `docker-compose.yml`.

### Issue: Vulkan not working

**Solution:**

1. Verify Vulkan on host: `vulkaninfo`
2. Check environment variable: `VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json`
3. Run test: `docker-compose exec nvidia-vulkan-ubuntu-sandbox vulkaninfo`

### Issue: Cannot access USB devices

**Solution:**

1. Check host permissions: `ls -la /dev/bus/usb`
2. Run the container with elevated privileges (edit `docker-compose.yml`):

   ```yaml
   privileged: true
   ```

3. Or add specific capabilities:

   ```yaml
   cap_add:
     - SYS_ADMIN
   ```

### Issue: Web interface not loading

**Solution:**

1. Check if the container is running: `docker-compose ps`
2. Check logs: `docker-compose logs novnc`
3. Verify port 6901 is not already in use: `netstat -an | grep 6901`
4. Try accessing via: `http://127.0.0.1:6901`

### Issue: Desktop environment crashes

**Solution:**

1. Increase shared memory (edit `docker-compose.yml`):

   ```yaml
   shm_size: '4gb'
   ```

2. Check logs: `docker-compose logs xfce4`
3. Restart the container: `docker-compose restart`

## Advanced Usage

### Connect via VNC Client

Instead of the web browser, use a VNC client:

```text
Host: localhost
Port: 5901
Password: ubuntu
```

### Execute Commands in Container

```bash
# Interactive shell
docker-compose exec nvidia-vulkan-ubuntu-sandbox bash

# Run as ubuntu user
docker-compose exec -u ubuntu nvidia-vulkan-ubuntu-sandbox bash

# Single command
docker-compose exec nvidia-vulkan-ubuntu-sandbox nvidia-smi
```

### Persist Data

Add volume mounts to `docker-compose.yml`:

```yaml
volumes:
   - ./data:/home/ubuntu/data
   - ./config:/home/ubuntu/.config
```

### Install Additional Software

```bash
# Enter container as root
docker-compose exec nvidia-vulkan-ubuntu-sandbox bash

# Install packages
apt-get update
apt-get install -y your-package

# Or create a custom Dockerfile extending this one
```

## Security Considerations

⚠️ **Important Security Notes:**

1. **Privileged Mode**: Only use `privileged: true` if absolutely necessary
2. **USB Passthrough**: Only pass specific devices you need
3. **Network Exposure**: By default, only exposed to localhost (127.0.0.1)
4. **Password**: Change the default VNC password for production use
5. **Container Updates**: Regularly rebuild to get security updates

### Change VNC Password

Edit `Dockerfile` before building:

```dockerfile
RUN x11vnc -storepasswd YOUR_PASSWORD /home/ubuntu/.vnc/passwd
```

## Performance Tips

1. **Allocate adequate resources**:
   - Minimum 4GB RAM
   - 2+ CPU cores
   - Adequate GPU memory

2. **Network optimization**:
   - Use `network_mode: host` for better performance (less secure)

3. **Resolution settings**:
   - Lower resolution = better performance over network
   - Start with 1920x1080, adjust as needed

## Humanoid Simulation & VR Best Practices

- **GPU pipeline**: keep `NVIDIA_VISIBLE_DEVICES=all` plus `NVIDIA_DRIVER_CAPABILITIES=graphics,compute,utility,display,video` (or simply `all`) so Unreal/Unity, Isaac Sim, or custom simulators can access full graphics + video encode paths.
- **Large shared memory**: raise `shm_size` to `4gb` or more for VR runtimes that map big swap chains; add:

   ```yaml
   ulimits:
      memlock: -1
   ```

   if simulators request pinned memory.
- **USB/VR passthrough**: map the specific headset/controller nodes for lower attack surface:

   ```yaml
   devices:
      - /dev/bus/usb/001/004:/dev/bus/usb/001/004  # HMD
      - /dev/bus/usb/001/005:/dev/bus/usb/001/005  # Controller dongle
   ```

   Combine with `ENV UDEV=on` in some runtimes (e.g., SteamVR) so hot-plug works.
- **Audio + microphone**: mount host PulseAudio socket for VR voice/chat: `- ~/.config/pulse:/home/ubuntu/.config/pulse` and `- /run/user/1000/pulse:/run/user/1000/pulse` then export `PULSE_SERVER=unix:/run/user/1000/pulse/native`.
- **Sensors & IMUs**: if your humanoid sim streams data from physical IMUs, expose them via `devices` (e.g., `/dev/ttyUSB0`) and add `group_add: - dialout` for serial access.
- **Timing & physics**: give the container exclusive cores using `cpuset` and optionally `cpu_rt_runtime_us` if you enable the Docker daemon’s real-time flag; this reduces jitter in control loops.
- **XR runtimes**: keep host OpenXR runtime libraries under a bind mount (e.g., `./openxr:/opt/openxr`) so you can swap vendor runtimes without rebuilding.
- **Display server**: prefer direct noVNC usage only for monitoring. For latency-sensitive VR previews, run the simulator headlessly (noVNC off) and stream the result through the VR runtime that talks straight to the passed-through USB devices.
- **Testing flow**: inside the container run `vulkaninfo`, `nvidia-smi dmon`, and your simulator’s built-in benchmark after every driver upgrade to confirm nothing regressed before long training runs.

## Contributing

Feel free to submit issues, fork the repository, and create pull requests for any improvements.

## License

This project is provided as-is for educational and development purposes.

## Resources

- [NVIDIA Container Toolkit](https://github.com/NVIDIA/nvidia-container-toolkit)
- [Vulkan API](https://www.vulkan.org/)
- [noVNC Project](https://novnc.com/)
- [Docker Documentation](https://docs.docker.com/)
- [XFCE Desktop](https://www.xfce.org/)

## Version Information

- Ubuntu: 24.04 LTS
- NVIDIA Driver: 550
- Vulkan API: Latest from Ubuntu repositories
- noVNC: Latest from Ubuntu repositories
- XFCE: 4.x (from Ubuntu 24.04)
