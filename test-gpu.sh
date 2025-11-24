#!/bin/bash

# Test GPU and Vulkan functionality

echo "=== GPU and Vulkan Test ==="
echo ""

# Test NVIDIA GPU
echo "1. Testing NVIDIA GPU..."
if command -v nvidia-smi &> /dev/null; then
    nvidia-smi
    echo ""
    echo "NVIDIA GPU: ✓ Available"
else
    echo "NVIDIA GPU: ✗ Not available or nvidia-smi not found"
fi

echo ""
echo "2. Testing Vulkan support..."
if command -v vulkaninfo &> /dev/null; then
    echo "Vulkan Info Summary:"
    vulkaninfo --summary
    echo ""
    echo "Vulkan: ✓ Available"
else
    echo "Vulkan: ✗ Not available or vulkaninfo not found"
fi

echo ""
echo "3. Checking GPU device nodes..."
if [ -d /dev/dri ]; then
    echo "DRI devices:"
    ls -la /dev/dri/
    echo "DRI: ✓ Available"
else
    echo "DRI: ✗ Not available"
fi

echo ""
echo "4. Checking NVIDIA device nodes..."
if [ -e /dev/nvidia0 ]; then
    echo "NVIDIA devices:"
    ls -la /dev/nvidia*
    echo "NVIDIA devices: ✓ Available"
else
    echo "NVIDIA devices: ✗ Not available (may need --gpus all or privileged mode)"
fi

echo ""
echo "5. Environment variables:"
echo "NVIDIA_VISIBLE_DEVICES: $NVIDIA_VISIBLE_DEVICES"
echo "NVIDIA_DRIVER_CAPABILITIES: $NVIDIA_DRIVER_CAPABILITIES"
echo "VK_ICD_FILENAMES: $VK_ICD_FILENAMES"

echo ""
echo "=== Test Complete ==="
