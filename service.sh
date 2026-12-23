#!/system/bin/sh
MODDIR=${0%/*}

PKGS="com.tencent.ig com.tencent.tmgp.pubgmhd com.pubg.krmobile com.pubg.imobile com.rekoo.pubgm com.vng.pubgmobile com.tencent.tmgp.pubgm"

UPD="$MODDIR/update_module_desc.sh"
[ -f "$UPD" ] || exit 0
sh "$UPD" "$MODDIR"
(
  n=0
  while [ "$n" -lt 20 ]; do
    sleep 30
    sh "$UPD" "$MODDIR"
    n=$((n + 1))
  done
) &

# Capture the first failing menu stage automatically after a target starts.
(
  n=0
  while [ "$n" -lt 240 ]; do
    sleep 15
    for pkg in $PKGS; do
      if pidof "$pkg" >/dev/null 2>&1; then
        sh "$MODDIR/diagnose.sh" > "$MODDIR/menu_diagnosis.txt.tmp" 2>&1
        mv -f "$MODDIR/menu_diagnosis.txt.tmp" "$MODDIR/menu_diagnosis.txt"
        chmod 644 "$MODDIR/menu_diagnosis.txt" 2>/dev/null
        break
      fi
    done
    n=$((n + 1))
  done
) &
