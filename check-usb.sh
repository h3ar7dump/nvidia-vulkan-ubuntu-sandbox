#!/bin/bash

# List and monitor USB devices in the container

echo "=== USB Devices Monitor ==="
echo ""

# Check if running with sufficient privileges
if [ ! -r /dev/bus/usb ]; then
    echo "Warning: Cannot access /dev/bus/usb"
    echo "Make sure the container has the correct device mappings and permissions"
    echo ""
fi

# List all USB devices
echo "Connected USB Devices:"
lsusb

echo ""
echo "Detailed USB device tree:"
lsusb -t

echo ""
echo "USB device details from /sys:"
if [ -d /sys/bus/usb/devices ]; then
    for device in /sys/bus/usb/devices/*; do
        if [ -f "$device/idVendor" ] && [ -f "$device/idProduct" ]; then
            vendor=$(cat "$device/idVendor" 2>/dev/null)
            product=$(cat "$device/idProduct" 2>/dev/null)
            manufacturer=$(cat "$device/manufacturer" 2>/dev/null)
            productname=$(cat "$device/product" 2>/dev/null)
            
            if [ -n "$vendor" ] && [ -n "$product" ]; then
                echo "Device: $vendor:$product - $manufacturer $productname"
            fi
        fi
    done
else
    echo "Warning: /sys/bus/usb/devices not accessible"
fi

echo ""
echo "To add specific USB device to container, update docker-compose.yml:"
echo "devices:"
echo "  - /dev/bus/usb/BUS/DEVICE:/dev/bus/usb/BUS/DEVICE"
