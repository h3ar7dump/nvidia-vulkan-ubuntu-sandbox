# Ubuntu 24.04 with noVNC, NVIDIA GPU, Vulkan, and USB passthrough support
FROM ubuntu:24.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive \
    DISPLAY=:1 \
    VNC_PORT=6901 \
    NO_VNC_PORT=6901 \
    VNC_RESOLUTION=1920x1080 \
    VNC_COL_DEPTH=24 \
    LANG=en_US.UTF-8 \
    LANGUAGE=en_US:en \
    LC_ALL=en_US.UTF-8

# Install base packages and utilities
RUN apt-get update && apt-get install -y \
    wget \
    curl \
    ca-certificates \
    gnupg \
    software-properties-common \
    apt-transport-https \
    locales \
    && locale-gen en_US.UTF-8 \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install NVIDIA drivers and CUDA toolkit
RUN apt-get update && apt-get install -y \
    nvidia-driver-550 \
    nvidia-utils-550 \
    libnvidia-gl-550 \
    nvidia-cuda-toolkit \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Vulkan support
RUN apt-get update && apt-get install -y \
    vulkan-tools \
    vulkan-validationlayers \
    libvulkan1 \
    libvulkan-dev \
    mesa-vulkan-drivers \
    vulkan-icd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install desktop environment (XFCE) and VNC components
RUN apt-get update && apt-get install -y \
    xfce4 \
    xfce4-goodies \
    xfce4-terminal \
    dbus-x11 \
    x11-xserver-utils \
    supervisor \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install noVNC stack and supporting tools
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-numpy \
    net-tools \
    novnc \
    websockify \
    x11vnc \
    xvfb \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install USB utilities for device passthrough
RUN apt-get update && apt-get install -y \
    usbutils \
    usb-modeswitch \
    libusb-1.0-0 \
    libusb-1.0-0-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install additional useful tools
RUN apt-get update && apt-get install -y \
    vim \
    nano \
    git \
    htop \
    firefox \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Create desktop user for VNC/noVNC access (handle base image ubuntu user)
RUN if id -u ubuntu >/dev/null 2>&1; then \
        usermod -a -G video,render ubuntu && chsh -s /bin/bash ubuntu; \
    else \
        useradd -m -s /bin/bash -G video,render ubuntu; \
    fi && \
    mkdir -p /home/ubuntu && \
    echo "ubuntu:ubuntu" | chpasswd

# Setup VNC password
RUN mkdir -p /home/ubuntu/.vnc && \
    x11vnc -storepasswd ubuntu /home/ubuntu/.vnc/passwd && \
    chown -R ubuntu:ubuntu /home/ubuntu/.vnc

# Configure noVNC
RUN ln -s /usr/share/novnc/vnc.html /usr/share/novnc/index.html

# Create necessary directories
RUN mkdir -p /var/run/supervisor /var/log/supervisor

# Copy configuration files
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY start-desktop.sh /usr/local/bin/start-desktop.sh
RUN chmod +x /usr/local/bin/start-desktop.sh

# Expose ports
EXPOSE 6901 5901

# Set working directory
WORKDIR /home/ubuntu

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=60s --retries=3 \
    CMD curl -f http://localhost:6901/ || exit 1

# Start supervisor
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]
