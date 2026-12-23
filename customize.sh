#!/system/bin/sh
# Install hook for Magisk / KernelSU / APatch module installer.
MODDIR=${MODPATH:-${0%/*}}

ui_print "- Eagleknife: applying permissions (companion reads payload from module dir)"

PKGS="com.tencent.ig com.tencent.tmgp.pubgmhd com.pubg.krmobile com.pubg.imobile com.rekoo.pubgm com.vng.pubgmobile com.tencent.tmgp.pubgm"

find "$MODDIR" -type d -exec chmod 755 {} \;
[ -f "$MODDIR/post-fs-data.sh" ] && chmod 755 "$MODDIR/post-fs-data.sh"
[ -f "$MODDIR/service.sh" ] && chmod 755 "$MODDIR/service.sh"
[ -f "$MODDIR/clock_sync.sh" ] && chmod 755 "$MODDIR/clock_sync.sh"
[ -f "$MODDIR/update_module_desc.sh" ] && chmod 755 "$MODDIR/update_module_desc.sh"
find "$MODDIR/zygisk" -type f 2>/dev/null | while read -r f; do chmod 755 "$f"; done
find "$MODDIR/payload" -type f 2>/dev/null | while read -r f; do chmod 644 "$f"; done
[ -f "$MODDIR/inject.conf" ] && chmod 644 "$MODDIR/inject.conf"
[ -f "$MODDIR/auth.conf" ] && chmod 644 "$MODDIR/auth.conf"
[ -f "$MODDIR/features.conf" ] && chmod 644 "$MODDIR/features.conf"
[ -f "$MODDIR/zygote.status" ] && chmod 644 "$MODDIR/zygote.status"
[ -f "$MODDIR/debug.status" ] && chmod 644 "$MODDIR/debug.status"

# R17: 首次安装就把所有区域写进 inject.conf，WebUI 直接可见可改
CONF="$MODDIR/inject.conf"
[ -f "$CONF" ] || : > "$CONF"
for pkg in $PKGS; do
    grep -q "^$pkg=" "$CONF" 2>/dev/null || echo "$pkg=1" >> "$CONF"
done
chmod 644 "$CONF" 2>/dev/null

PAYLOAD="$MODDIR/payload/libPUBGM.so"
if [ ! -f "$PAYLOAD" ]; then
    ui_print "! Eagleknife payload missing: payload/libPUBGM.so"
    ui_print "! Run pack.bat option 3 or 4, then re-flash"
    exit 1
fi
PAYLOAD_SIZE=$(wc -c < "$PAYLOAD" 2>/dev/null || echo 0)
if [ "$PAYLOAD_SIZE" -lt 100000 ]; then
    ui_print "! Eagleknife payload too small ($PAYLOAD_SIZE bytes)"
    exit 1
fi
ui_print "- Eagleknife payload OK ($PAYLOAD_SIZE bytes)"

STUB="$MODDIR/zygisk/arm64-v8a.so"
if [ ! -f "$STUB" ]; then
    ui_print "! Eagleknife zygisk stub missing: zygisk/arm64-v8a.so"
    exit 1
fi
STUB_SIZE=$(wc -c < "$STUB" 2>/dev/null || echo 0)
ui_print "- Eagleknife zygisk stub OK ($STUB_SIZE bytes, region gate R17)"

if [ -d "$MODDIR/webroot" ]; then
    ui_print "- Eagleknife: webroot ready (Magisk/KSU WebUI)"
    chmod 755 "$MODDIR/webroot"
    find "$MODDIR/webroot" -type d -exec chmod 755 {} \;
    find "$MODDIR/webroot" -type f -exec chmod 644 {} \;
fi

chcon -R u:object_r:system_file:s0 "$MODDIR" 2>/dev/null

# Clear any private copy from the previous module before the next game launch.
for pkg in $PKGS; do
  rm -f "/data/data/$pkg/files/Magic/libPUBGM.so" 2>/dev/null
done
