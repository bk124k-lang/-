#!/system/bin/sh
# Run as root: sh /data/adb/modules/Magic/diagnose.sh
MODDIR=${0%/*}
PKGS="com.tencent.ig com.tencent.tmgp.pubgmhd com.pubg.krmobile com.pubg.imobile com.rekoo.pubgm com.vng.pubgmobile com.tencent.tmgp.pubgm"

echo '=== module ==='
cat "$MODDIR/inject.conf" "$MODDIR/zygote.status" 2>/dev/null
echo '=== abi ==='
getprop ro.product.cpu.abilist 2>/dev/null
getprop ro.build.version.release 2>/dev/null
for pkg in $PKGS; do
  echo "=== $pkg ==="
  pid=$(pidof "$pkg" 2>/dev/null)
  echo "pid=$pid"
  for name in startup.status menu.status inject.status; do
    path="/data/data/$pkg/files/Magic/$name"
    if [ -f "$path" ]; then
      echo "--- $name ---"
      cat "$path"
    else
      echo "$name=missing"
    fi
  done
  if [ -n "$pid" ]; then
    for one in $pid; do
      if grep -q 'files/Magic/libPUBGM.so' "/proc/$one/maps" 2>/dev/null; then
        echo "payload_mapped=$one"
      else
        echo "payload_not_mapped=$one"
      fi
      abi=$(grep -m1 -o 'lib/arm64/' "/proc/$one/maps" 2>/dev/null)
      [ -n "$abi" ] && echo "process_abi=arm64" || echo "process_abi=arm32_or_unknown"
      grep -m1 -o 'libUE4\.so' "/proc/$one/maps" 2>/dev/null
    done
  fi
done
echo '=== loader and payload errors ==='
logcat -d -t 3000 2>/dev/null | grep -E 'MagicMinimalPayload|Eagleknife|EagleKnife|libPUBGM.so|JNI_GetCreatedJavaVMs' | tail -80
