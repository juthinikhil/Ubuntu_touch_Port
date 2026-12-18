#!/bin/sh
set -e
export PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

i=0
while [ "$i" -lt 45 ]; do
    if /usr/bin/lxc-attach -n android -- /system/bin/getprop sys.boot_completed 2>/dev/null | grep -q '^1$'; then
        break
    fi
    i=$((i + 1))
    sleep 1
done

OLD_FW_TIMEOUT=""
if [ -w /sys/class/firmware/timeout ]; then
    OLD_FW_TIMEOUT=$(cat /sys/class/firmware/timeout 2>/dev/null || echo 60)
    echo 3 > /sys/class/firmware/timeout 2>/dev/null || true
fi

/usr/bin/lxc-attach -n android -- /system/bin/sh -c '
    export PATH=/system/bin:/vendor/bin:/sbin
    for svc in irsc_util pd_mapper rmt_storage tftp_server vendor.per_mgr cnss-daemon; do
        state=$(/system/bin/getprop "init.svc.$svc" 2>/dev/null || true)
        [ "$state" = "running" ] || /system/bin/setprop ctl.start "$svc"
    done
'

/usr/sbin/lsmod | grep -q '^wlan ' || /usr/sbin/modprobe wlan

j=0
while [ "$j" -lt 20 ]; do
    if [ -d /sys/class/net/wlan0 ]; then
        break
    fi
    j=$((j + 1))
    sleep 1
done

if [ -n "$OLD_FW_TIMEOUT" ] && [ -w /sys/class/firmware/timeout ]; then
    echo "$OLD_FW_TIMEOUT" > /sys/class/firmware/timeout 2>/dev/null || true
fi
