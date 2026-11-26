#!/system/bin/sh
while [ "$(getprop sys.boot_completed)" != 1 ]; do sleep 5; done
sleep 10
LOG=/data/adb/oneplus_google_ota_blocker/boot.log
mkdir -p /data/adb/oneplus_google_ota_blocker
# A soft reboot may leave sys.boot_completed at 1 while Binder services restart.
attempt=0
until pm path com.google.android.gms 2>/dev/null | grep -q '^package:'; do
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 90 ]; then echo 'Binder services not ready; giving up' >> "$LOG"; exit 1; fi
  sleep 2
done
result=$(settings put global ota_disable_automatic_update 1 2>&1)
[ -n "$result" ] && printf '%s\n' "$result" >> "$LOG"
if [ "$(settings get global ota_disable_automatic_update 2>/dev/null)" = 1 ]; then echo 'automatic updates disabled' >> "$LOG"; else echo 'automatic update setting failed' >> "$LOG"; fi
for pkg in com.oplus.ota com.oplus.cota com.cota.notification com.oplus.romupdate; do
  result=$(pm disable-user --user 0 "$pkg" 2>&1)
  status=$?
  printf '%s\n' "$result" >> "$LOG"
  [ "$status" = 0 ] || echo "package unavailable or failed: $pkg" >> "$LOG"
done
for component in com.google.android.gms/.update.SystemUpdateService com.google.android.gms/.update.SystemUpdateGcmTaskService com.google.android.gms/.update.SystemUpdateActivity; do
  result=$(pm disable --user 0 "$component" 2>&1)
  status=$?
  printf '%s\n' "$result" >> "$LOG"
  [ "$status" = 0 ] || echo "component failed: $component" >> "$LOG"
done
