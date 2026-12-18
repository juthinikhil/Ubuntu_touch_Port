#!/bin/sh
G=/sys/kernel/config/usb_gadget/g1
mount -t configfs none /sys/kernel/config 2>/dev/null || true
sleep 2

# If usb-moded already bound ffs.adb and UDC is active, do not disturb it
if [ -n "$(cat "$G/UDC" 2>/dev/null)" ] && ls -l "$G/configs/c.1/" 2>/dev/null | grep -q 'ffs\.adb'; then
    systemctl is-active --quiet adbd.service || systemctl start adbd.service || true
    exit 0
fi

SERIAL=$(sed -n 's/.*androidboot\.serialno=\([^ ]*\).*/\1/p' /proc/cmdline 2>/dev/null | head -n 1)
[ -n "$SERIAL" ] || SERIAL="ubuntu-blueline"

mkdir -p "$G" "$G/strings/0x409" "$G/functions/ffs.adb" "$G/configs/c.1" "$G/configs/c.1/strings/0x409"
[ -f "$G/UDC" ] && echo "" > "$G/UDC" 2>/dev/null || true
for f in "$G/configs/c.1/"*; do
    [ -L "$f" ] && rm -f "$f"
done

echo "0x18d1" > "$G/idVendor"
echo "0x4ee7" > "$G/idProduct"
echo "$SERIAL" > "$G/strings/0x409/serialnumber"
echo "Google" > "$G/strings/0x409/manufacturer"
echo "Pixel 3 Ubuntu Touch" > "$G/strings/0x409/product"
echo "adb" > "$G/configs/c.1/strings/0x409/configuration"
ln -sf "$G/functions/ffs.adb" "$G/configs/c.1/f1"

systemctl is-active --quiet adbd.service || systemctl start adbd.service || true
for i in 1 2 3 4 5 6 7 8 9 10; do
    [ -e /dev/usb-ffs/adb/ep1 ] && break
    sleep 0.5
done

UDC=$(ls /sys/class/udc | grep -v dummy | head -n 1)
[ -n "$UDC" ] && echo "$UDC" > "$G/UDC"
