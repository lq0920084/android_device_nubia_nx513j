#!/sbin/sh
# nx513j-repartition-system3G-WIPES-DATA (generated)
TARGET=sys3g
OUTFD=$2
ui_print() { echo "ui_print $1" > /proc/self/fd/$OUTFD; echo "ui_print" > /proc/self/fd/$OUTFD; }
abort() { ui_print "ERROR: $1"; ui_print "Nothing was changed."; exit 1; }
DISK=/dev/block/mmcblk0
command -v sgdisk >/dev/null 2>&1 || abort "sgdisk not found (use TWRP)"
[ "$(getprop ro.product.device)" = NX513J ] || [ "$(getprop ro.build.product)" = NX513J ] || abort "this zip is only for NX513J"
info()  { sgdisk --info=$1 $DISK 2>/dev/null; }
first() { info $1 | grep "^First sector:" | cut -d' ' -f3; }
last()  { info $1 | grep "^Last sector:" | cut -d' ' -f3; }
name()  { info $1 | grep "^Partition name:" | cut -d"'" -f2; }
layout() {
  [ "$(first 23)" = 4063232 ] && [ "$(last 23)" = 4587519 ] && [ "$(name 23)" = cache ] && [ "$(last 30)" = 61071326 ] && [ "$(name 30)" = userdata ] || { echo unknown; return; }
  if [ "$(name 22)" = system ] && [ "$(first 22)" = 597088 ] && [ "$(last 22)" = 4004959 ] && [ "$(first 30)" = 4758592 ] && [ -z "$(name 31)" ]; then echo stock
  elif [ "$(name 22)" = vendor ] && [ "$(first 22)" = 597088 ] && [ "$(last 22)" = 4004959 ] && [ "$(name 31)" = system ] && [ "$(first 31)" = 4758592 ] && [ "$(last 31)" = 11050047 ] && [ "$(first 30)" = 11051008 ]; then echo sys3g
  else echo unknown; fi
}
# 1.84GB intermediate layout (system 597088-4456447, cache 4456448-4587519)
is1840() { [ "$(name 22)" = system ] && [ "$(last 22)" = 4456447 ] && [ "$(first 23)" = 4456448 ] && [ "$(first 30)" = 4758592 ] && [ -z "$(name 31)" ]; }
# kernel already uses the GPT on disk? (i.e. recovery was rebooted after the change)
kernel_synced() { for n in 22 23 30; do [ "$(cat /sys/block/mmcblk0/mmcblk0p$n/start 2>/dev/null)" = "$(first $n)" ] || return 1; done; }
finish_formats() {
  kernel_synced || { ui_print "Kernel still uses the old table: Reboot > Recovery, then flash this zip again."; exit 0; }
  umount /data /sdcard 2>/dev/null; umount /cache 2>/dev/null
  U=/dev/block/bootdevice/by-name/userdata; C=/dev/block/bootdevice/by-name/cache
  mkdir -p /data /cache
  if mount -t ext4 $U /data 2>/dev/null || mount -t f2fs $U /data 2>/dev/null; then ui_print "userdata already formatted, kept."; umount /data
  else
    SZ=$(( $(cat /sys/class/block/$(basename $(readlink -f $U))/size) * 512 - 16384 ))
    ui_print "Formatting userdata ($((SZ/1048576)) MiB)..."
    dd if=/dev/zero of=$U bs=512 seek=$((SZ/512)) count=32 2>/dev/null
    make_ext4fs -l $SZ -a /data $U >/dev/null 2>&1 || abort "userdata format failed"
  fi
  if mount -t ext4 $C /cache 2>/dev/null; then umount /cache; else ui_print "Formatting cache..."; make_ext4fs -a /cache $C >/dev/null 2>&1; fi
  ui_print "Done. Now Wipe > Format System (optional) and install a ROM built for this layout."
  exit 0
}
write_gpt() { # args: sgdisk arguments
  umount /system /system_root /vendor /cache /data /sdcard 2>/dev/null
  B=/tmp/nx513j-gpt-$(date +%Y%m%d%H%M%S).bin; sgdisk --backup=$B $DISK >/dev/null
  ui_print "GPT backup (lost with userdata!): $B"
  ui_print "Writing partition table..."
  sgdisk --set-alignment=2 "$@" $DISK >/dev/null 2>&1
  if [ "$(layout)" != "$TARGET" ]; then ui_print "Write failed, restoring backup..."; sgdisk --load-backup=$B $DISK >/dev/null 2>&1; abort "sgdisk failed"; fi
  sgdisk --verify $DISK | grep -q "No problems found" || ui_print "WARNING: sgdisk --verify reported problems"
  ui_print ""
  ui_print "Partition table written. INTERNAL STORAGE IS NOW GONE."
  ui_print "NEXT: Reboot > Recovery, then flash this SAME zip again"
  ui_print "      (it formats userdata and cache)."
  exit 0
}
SYS="--typecode=%s:97D7B011-54DA-4835-B3C4-917AD6E73D74 --partition-guid=%s:4E8D77B0-720C-0A36-6EA0-6A57209A0DC9 --change-name=%s:system --attributes=%s:set:60"
CACHE="--new=23:4063232:4587519 --typecode=23:5594C694-C871-4B5F-90B1-690A6F68E0F7 --partition-guid=23:6E02865E-A4AE-B840-6B9E-41A4F863C31A --change-name=23:cache"
UD="--typecode=30:1B81E7E6-F50D-419B-A739-2AEEF8DA3335 --partition-guid=30:3BA35E3B-2D06-EC11-30ED-EE3D0426A09C --change-name=30:userdata"
sysargs() { echo "$SYS" | sed "s/%s/$1/g"; }
ui_print "NX513J repartition: system 3GB (p31), old system -> vendor (p22),"
ui_print "userdata shrunk by 3GB. WIPES INTERNAL STORAGE."
L=$(layout)
[ "$L" = sys3g ] && { ui_print "Layout already applied."; finish_formats; }
is1840 && abort "1.84GB layout detected: flash the restore-stock zip first"
[ "$L" = stock ] || abort "unknown partition layout"
write_gpt --delete=30 --delete=23 --delete=22 \
  --new=22:597088:4004959 --typecode=22:0FC63DAF-8483-4772-8E79-3D69D8477DE4 --partition-guid=22:R --change-name=22:vendor \
  $CACHE --new=30:11051008:61071326 $UD --new=31:4758592:11050047 $(sysargs 31)
