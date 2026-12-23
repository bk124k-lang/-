#!/system/bin/sh
# Keep settings and item selections, but start action features disabled.
MODDIR=${1:-${0%/*}}
CONF="$MODDIR/features.conf"
[ -f "$CONF" ] || exit 0
sed -i \
  -e 's/^speed\.chase=.*/speed.chase=0/' \
  -e 's/^speed\.trigger=.*/speed.trigger=0/' \
  -e 's/^speed\.acceleration=.*/speed.acceleration=0/' \
  -e 's/^speed\.accelerationTrigger=.*/speed.accelerationTrigger=0/' \
  -e 's/^speed\.peekMaster=.*/speed.peekMaster=0/' \
  -e 's/^speed\.pickupMaster=.*/speed.pickupMaster=0/' \
  -e 's/^speed\.knifeMethodMaster=.*/speed.knifeMethodMaster=0/' \
  -e 's/^speed\.fastDrop=.*/speed.fastDrop=0/' \
  -e 's/^speed\.enemyPickup=.*/speed.enemyPickup=0/' \
  -e 's/^speed\.damagePickup=.*/speed.damagePickup=0/' \
  -e 's/^rage\.enabled=.*/rage.enabled=0/' \
  -e 's/^feat_chase=.*/feat_chase=0/' \
  -e 's/^feat_accel=.*/feat_accel=0/' \
  -e 's/^feat_auto_pickup=.*/feat_auto_pickup=0/' \
  -e 's/^feat_guard=.*/feat_guard=0/' "$CONF"
for key in speed.chase speed.trigger speed.acceleration speed.accelerationTrigger speed.peekMaster speed.pickupMaster speed.knifeMethodMaster speed.fastDrop speed.enemyPickup speed.damagePickup rage.enabled feat_chase feat_accel feat_auto_pickup feat_guard; do
  grep -Fqx "$key=0" "$CONF" || printf '%s=0\n' "$key" >> "$CONF"
done
