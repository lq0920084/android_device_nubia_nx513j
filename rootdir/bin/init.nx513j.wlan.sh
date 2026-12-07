#!/system/bin/sh
# Load the prima WiFi module once WCNSS is up. On this kernel prima is a
# module, and insmod fails with ENODEV until WCNSS has been triggered, so
# retry for up to a minute. The Oreo WiFi HAL cannot load modules itself.
# prima reads WCNSS_qcom_cfg.ini through a symlink into /data/misc/wifi;
# after a data wipe the file is missing and module init fails, so seed it.
ini=/data/misc/wifi/WCNSS_qcom_cfg.ini
if [ ! -f $ini ]; then
    cp /system/vendor/etc/wifi/WCNSS_qcom_cfg.ini $ini
    chown wifi:wifi $ini
    chmod 660 $ini
fi

for i in $(seq 1 60); do
    if grep -q '^wlan ' /proc/modules || insmod /system/vendor/lib/modules/wlan.ko; then
        chown wifi:wifi /sys/module/wlan/parameters/fwpath
        setprop wlan.driver.status ok
        exit 0
    fi
    sleep 1
done
log -t nx513j-wlan "failed to load wlan.ko"
exit 1
