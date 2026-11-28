#!/bin/sh
# Read-only original router diagnostics; does not change settings.
for c in 'cat /proc/cpuinfo' 'cat /proc/meminfo' 'cat /proc/mtd' 'cat /proc/cmdline' 'lsusb' 'lsusb -t' 'ls -l /dev/ttyUSB* /dev/ttyACM* /dev/cdc-wdm*' 'ifconfig -a' 'swconfig dev switch0 show' 'ls /sys/class/leds' 'cat /sys/kernel/debug/gpio'; do
 echo "--- $c"; sh -c "$c" 2>&1
done
for p in /sys/bus/usb/devices/*; do
 [ -f "$p/idVendor" ] || continue
 echo "--- $p"; cat "$p/idVendor" "$p/idProduct" "$p/product" 2>/dev/null
done
dmesg | grep -iE 'usb|tty|gpio|mtd|spi|switch|ethernet|ram|memory' 
