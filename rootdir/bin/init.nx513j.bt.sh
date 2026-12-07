#!/system/bin/sh
# The Bluetooth HAL (Android 9+) aborts when it finds no BD address. On this
# WCNSS device the controller takes its real address from NV, so the HAL only
# needs a stable placeholder: create a random, locally administered one once.
prop=persist.service.bdroid.bdaddr
[ -n "$(getprop $prop)" ] && exit 0
b=$(od -An -tx1 -N5 /dev/urandom | tr -d ' \n')
addr=$(echo "22$b" | sed 's/\(..\)/\1:/g; s/:$//')
setprop $prop "$addr"
log -t nx513j-bt "generated BD address placeholder"
