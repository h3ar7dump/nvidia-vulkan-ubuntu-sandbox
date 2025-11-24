#!/bin/bash

# Start Desktop Environment Script
echo "Starting desktop environment..."

# Set display
export DISPLAY=:1

# Create .Xauthority if it doesn't exist
touch /home/ubuntu/.Xauthority
chown ubuntu:ubuntu /home/ubuntu/.Xauthority

# Configure NVIDIA and Vulkan
if [ -d "/usr/share/vulkan/icd.d" ]; then
    echo "Configuring Vulkan for NVIDIA..."
    export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/nvidia_icd.json
fi

# Check GPU availability
if command -v nvidia-smi &> /dev/null; then
    echo "NVIDIA GPU detected:"
    nvidia-smi
else
    echo "Warning: NVIDIA GPU not detected or nvidia-smi not available"
fi

# Check Vulkan support
if command -v vulkaninfo &> /dev/null; then
    echo "Vulkan support available"
    vulkaninfo --summary || echo "Warning: Could not get Vulkan info"
else
    echo "Warning: Vulkan tools not available"
fi

# List USB devices
echo "Available USB devices:"
lsusb || echo "Warning: Could not list USB devices"

# Start the desktop
echo "Desktop environment ready!"
echo "Access via web browser at: http://localhost:6901"
echo "VNC password: ubuntu"
